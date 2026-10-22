import base64
import os

from django.db.models import Q, Avg

from django.contrib import messages
from django.contrib.auth import authenticate,login as auth_login , logout
from django.contrib.auth.models import User, Group
from django.http import JsonResponse
from django.shortcuts import render, redirect
from django.contrib.auth.decorators import login_required

# Create your views here.
from django.views.decorators.cache import never_cache
from django.views.decorators.csrf import csrf_exempt


# from myapp.models import Eye_Specialist, ConsultationSchedule, Complaint, Notification, Category, Store, Product, \
#     UserProfile, Booking, BookingPayment, Chat_new
from .models import *
from datetime import datetime,date
import json


def home(request):
    return  render(request,'index.html')

@csrf_exempt
def login(request):
    if request.method=='POST':
        username=request.POST['username']
        password=request.POST['password']

        a = User.objects.filter(username=username).first()
        if a is None:
            messages.error(request, 'Incorrect username')
            return redirect('login')
        else:
            if username == a.username:

                user = authenticate(request, username=username, password=password)

                if user is not None:
                    auth_login(request, user)
                    request.session['user_id'] = user.id

                    if user.groups.filter(name='admin').exists():
                        return redirect('admin_home')

                    elif user.groups.filter(name='eye_specialist').exists():
                        eye_specialist = Eye_Specialist.objects.get(USER=user)
                        request.session['eye_specialist_id'] = eye_specialist.id

                        if eye_specialist.approval_status == 'approved':
                            return redirect('eye_specialist_home')
                        else:
                            messages.error(request, 'your registration is pending approval ')
                            return redirect('login')

                    elif user.groups.filter(name='store').exists():
                        store = Store.objects.get(USER=user)
                        request.session['store_id'] = store.id

                        if store.approval_status == 'approved':
                            return redirect('store_home')
                        else:
                            messages.error(request, 'your registration is pending approval ')
                            return redirect('login')

                    else:
                        messages.error(request, 'User does not belong to valid group')
                        return redirect('login')

                else:
                    messages.error(request, 'invalid username or password')
                    return redirect('login')
            else:
                messages.error(request, 'invalid username or password')
                return redirect('login')

    return render(request,'login.html')



@login_required(login_url='login')
@never_cache
def logout_view(request):
    logout(request)
    request.session.flush()
    messages.success(request, "Logged out successfully.")
    return redirect('login')



# ======================== Admin ===============================================================


@login_required(login_url='login')
@never_cache
def admin_home(request):
    return render(request,'admin_home.html')

@login_required(login_url='login')
@never_cache
def admin_view_eye_specialist(request):
    eye_specialist=Eye_Specialist.objects.all()
    return render(request,'admin_view_eye_specialist.html',{'eye_specialist':eye_specialist})

@login_required(login_url='login')
@never_cache
def admin_approve_eye_specialist(request,id):
    eye_specialist=Eye_Specialist.objects.get(id=id)
    eye_specialist.approval_status="approved"
    eye_specialist.save()
    print("Approved")
    return redirect('admin_view_eye_specialist')

@login_required(login_url='login')
@never_cache
def admin_reject_eye_specialist(request,id):
    eye_specialist=Eye_Specialist.objects.get(id=id)
    eye_specialist.approval_status='rejected'
    eye_specialist.save()
    print('rejected')
    return redirect('admin_view_eye_specialist')






@login_required(login_url='login')
@never_cache
def admin_view_users(request):
    user=UserProfile.objects.all()
    return render(request,'admin_view_users.html',{'user':user})



@login_required(login_url='login')
@never_cache
def admin_view_store(request):
    stores=Store.objects.all()
    return render(request,'admin_view_store.html',{'stores':stores})

@login_required(login_url='login')
@never_cache
def admin_approve_store(request,id):
    store=Store.objects.get(id=id)
    store.approval_status="approved"
    store.save()
    print("Approved")
    return redirect('admin_view_store')

@login_required(login_url='login')
@never_cache
def admin_reject_store(request,id):
    store=Store.objects.get(id=id)
    store.approval_status='rejected'
    store.save()
    print('rejected')
    return redirect('admin_view_store')




@login_required(login_url='login')
@never_cache
def admin_view_store_products(request, store_id):
    store = Store.objects.get(id=store_id)
    products = Product.objects.filter(store=store).order_by('-id')

    product_list = []
    for p in products:
        # Total orders
        total_orders = Orders.objects.filter(product=p, status='paid').count()

        # Ratings
        ratings = Rating.objects.filter(product=p)
        if ratings.exists():
            avg_rating = sum([float(r.rating) for r in ratings if r.rating]) / ratings.count()
        else:
            avg_rating = 0

        product_list.append({
            'product': p,
            'total_orders': total_orders,
            'avg_rating': round(avg_rating, 1),
            'ratings': ratings
        })

    context = {
        'store': store,
        'product_list': product_list
    }

    return render(request, 'admin_view_store_products.html', context)





@login_required(login_url='login')
@never_cache
def admin_view_product_orders(request, product_id):
    product = Product.objects.get(id=product_id)
    orders = Orders.objects.filter(product=product).order_by('-date')
    total_orders = orders.filter(status='paid').count()
    order_list = []
    for o in orders:
        quantity = o.cart.quantity if hasattr(o.cart, 'quantity') else 1
        amount = float(o.cart.product.price) * quantity
        order_list.append({
            'order': o,
            'quantity': quantity,
            'amount': amount,
        })

    context = {
        'product': product,
        'order_list': order_list,
        'total_orders': total_orders,
    }

    return render(request, 'admin_view_product_orders.html', context)


@login_required(login_url='login')
@never_cache
def admin_view_complaints(request):
    complaints=Complaint.objects.all()
    return render(request,'admin_view_complaints.html',{'complaints':complaints})

@login_required(login_url='login')
@never_cache
def admin_reply_complaints(request,id):
    complaint=Complaint.objects.get(id=id)

    if request.method=='POST':
        complaint.reply=request.POST['reply']
        complaint.save()
        return redirect('admin_view_complaints')

    return  render(request,'admin_reply_complaints.html',{'complaint':complaint})




@login_required(login_url='login')
@never_cache
def admin_send_notification(request):
    if request.method == 'POST':
        eye_specialist_id = request.POST['eye_specialist']
        notification_text = request.POST['notification_text']


        eye_specialist = Eye_Specialist.objects.get(id=eye_specialist_id)

        Notification.objects.create(
            eye_specialist=eye_specialist,
            notification_text=notification_text,
            date=date.today()
        )

        messages.success(request, 'Notification sent successfully!')
        return redirect('admin_send_notification')


    eye_specialists = Eye_Specialist.objects.all()
    notifications = Notification.objects.select_related('eye_specialist').order_by('-id')

    return render(request, 'admin_send_notification.html', {
        'eye_specialists': eye_specialists,
        'notifications': notifications
    })



# ======================================================================================

@login_required(login_url='login')
@never_cache
def admin_add_category(request):
    if request.method == "POST":
        category_name = request.POST.get("category_name")

        if Category.objects.filter(category_name=category_name).exists():
            messages.error(request, "Category already exists!")
        else:
            Category.objects.create(category_name=category_name)
            messages.success(request, "Category added successfully!")

        return redirect('admin_add_category')

    categories = Category.objects.all()
    return render(request, "admin_add_category.html", {"categories": categories})


@login_required(login_url='login')
@never_cache
def admin_edit_category(request, id):
    category = Category.objects.get(id=id)
    if request.method == "POST":
        new_name = request.POST["category_name"]

        category.category_name = new_name
        category.save()
        messages.success(request, "Category updated successfully!")
        return redirect('admin_add_category')

    return render(request, "admin_edit_category.html", {"category": category})


@login_required(login_url='login')
@never_cache
def admin_delete_category(request, id):
    category = Category.objects.get(id=id)
    category.delete()
    messages.success(request, "Category deleted successfully!")
    return redirect('admin_add_category')





@login_required(login_url='login')
@never_cache
def admin_view_feedbacks(request):
    feedbacks=Feedback.objects.all()
    return render(request,'admin_view_feedbacks.html',{'feedbacks':feedbacks})

# ===================== Eye_specialist ========================================================

@csrf_exempt
def eye_specialist_register(request):
    if request.method=='POST':
        username=request.POST['username']
        password=request.POST['password']
        name=request.POST['name']
        qualification=request.POST['qualification']
        phone=request.POST['phone']
        email=request.POST['email']
        place=request.POST['place']
        consultation_fees=request.POST['consultation_fees']
        latitude=request.POST['latitude']
        longitude=request.POST['longitude']
        proof=request.FILES['proof']


        if User.objects.filter(username=username).exists():
            messages.error(request,'username already exists!')
            return redirect('eye_specialist_register')

        user=User.objects.create_user(
            username=username,
            password=password
        )
        user.save()

        group=Group.objects.get(name='eye_specialist')
        user.groups.add(group)

        eye_specialist=Eye_Specialist.objects.create(
            USER=user,
            name=name,
            qualification=qualification,
            phone=phone,
            email=email,
            place=place,
            consultation_fees=consultation_fees,
            latitude=latitude,
            longitude=longitude,
            proof=proof
        )
        eye_specialist.save()
        messages.success(request,'Registration successful. Please wait for approval.')
        return redirect('login')

    return render(request,'eye_specialist_register.html')

@login_required(login_url='login')
@never_cache
def eye_specialist_home(request):
    return render(request ,'eye_specialist_home.html')





@login_required(login_url='login')
@never_cache
def eye_specialist_profile(request):
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)
    return render(request, 'eye_specialist_profile.html', {'eye_specialist': eye_specialist})




@login_required(login_url='login')
@never_cache
def eye_specialist_edit_profile(request):
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)

    if request.method == 'POST':
        eye_specialist.name = request.POST['name']
        eye_specialist.qualification = request.POST['qualification']
        eye_specialist.phone = request.POST['phone']
        eye_specialist.email = request.POST['email']
        eye_specialist.place = request.POST['place']
        eye_specialist.consultation_fees = request.POST['consultation_fees']
        eye_specialist.latitude = request.POST['latitude']
        eye_specialist.longitude = request.POST['longitude']


        if 'proof' in request.FILES:
            eye_specialist.proof = request.FILES['proof']

        eye_specialist.save()
        messages.success(request, 'Profile updated successfully.')
        return redirect('eye_specialist_profile')

    return render(request,'eye_specialist_edit_profile.html',{'eye_specialist': eye_specialist})



@login_required(login_url='login')
@never_cache
@csrf_exempt
def eye_specialist_add_consultating_time(request):
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)

    day_order = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']

    schedules = ConsultationSchedule.objects.filter(eye_specialist=eye_specialist)
    schedules = sorted(schedules, key=lambda x: day_order.index(x.day))

    if request.method == 'POST':
        day = request.POST['day']
        start_time = request.POST['start_time']
        end_time = request.POST['end_time']

        if ConsultationSchedule.objects.filter(
                eye_specialist=eye_specialist, day=day
        ).exists():
            messages.warning(request, f"Schedule already exists for {day} ")
        else:
            ConsultationSchedule.objects.create(
                eye_specialist=eye_specialist,
                day=day,
                start_time=start_time,
                end_time=end_time
            )
            messages.success(request, "Consulting schedule added successfully")

        return redirect('eye_specialist_add_consultating_time')

    context = {
        'schedules': schedules,
        'week_days': ConsultationSchedule.WEEK_DAYS
    }
    return render(request, 'eye_specialist_add_consultating_time.html', context)


@login_required(login_url='login')
@never_cache
@csrf_exempt
def eye_specialist_delete_consultation_time(request, id):
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)
    schedule = ConsultationSchedule.objects.get(id=id, eye_specialist=eye_specialist)
    schedule.delete()
    messages.success(request, f"Schedule for {schedule.day} deleted successfully.")
    return redirect('eye_specialist_add_consultating_time')





@login_required(login_url='login')
@never_cache
def eye_specialist_view_booking(request):
    eye_specialist = request.user

    bookings = Booking.objects.filter(
        consultation_schedule__eye_specialist__USER=eye_specialist
    ).select_related('user', 'consultation_schedule')

    booking_data = []

    for b in bookings:
        profile = UserProfile.objects.get(USER=b.user)
        schedule = b.consultation_schedule  # get schedule details
        booking_data.append({
            'booking_id': b.id,
            'user_name': b.user.username,
            'first_name': profile.first_name,
            'last_name': profile.last_name,
            'email': profile.email,
            'phone': profile.phone,
            'place': profile.place,
            'description': b.description,
            'booking_status': b.booking_status,
            'payment_status': b.payment_status,
            'created_at': b.created_at,
            'schedule_day': schedule.day,
            'schedule_start_time': schedule.start_time,
            'schedule_end_time': schedule.end_time,
        })

    return render(request,'eye_specialist_view_booking.html', {'bookings': booking_data})



@login_required(login_url='login')
@never_cache
def eye_specialist_approve_booking(request, booking_id):
    booking = get_object_or_404(Booking, id=booking_id)
    booking.booking_status = 'booking_confirmed'
    booking.save()
    return redirect('eye_specialist_view_booking')



@login_required(login_url='login')
@never_cache
def eye_specialist_reject_booking(request, booking_id):
    booking = get_object_or_404(Booking, id=booking_id)
    booking.booking_status = 'rejected'
    booking.save()
    return redirect('eye_specialist_view_booking')




@login_required(login_url='login')
@never_cache
def eye_specialist_view_paid_bookings(request):
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)

    paid_bookings = Booking.objects.filter(
        consultation_schedule__eye_specialist=eye_specialist,
        payment_status='paid'
    ).order_by('-created_at')
    return render(request, 'eye_specialist_view_paid_bookings.html', {'bookings': paid_bookings})


# ============================================================================================


@login_required(login_url='login')
@never_cache
def eye_specialist_send_complaints(request):
    if request.method=='POST':
        complaint_text=request.POST['complaint']
        Complaint.objects.create(
            user=request.user,
            complaint_text=complaint_text,
            date=date.today()
        )
        return redirect('eye_specialist_send_complaints')

    complaints = Complaint.objects.filter(user=request.user).order_by('-date')
    return render(request, 'eye_specialist_send_complaints.html', {'complaints': complaints})

# ==========================================================================================================



#
#
# import time
# from django.shortcuts import render
# from django.contrib.auth.decorators import login_required
# from django.views.decorators.cache import never_cache
# from myapp.prediction_new import predict_filelike, full_names
#
#
# @login_required(login_url='login')
# @never_cache
# def eye_specialist_check_eye(request):
#     context = {}
#
#     if request.method == "POST":
#         left_file = request.FILES.get("left_eye")
#         right_file = request.FILES.get("right_eye")
#
#         # 🧩 Check files present
#         if not left_file or not right_file:
#             context["error"] = "Please upload both left and right eye images."
#             return render(request, "eye_specialist_check_eye.html", context)
#
#         # 🧩 Validate extensions & size
#         allowed_ext = {"jpg", "jpeg", "png"}
#         for f in (left_file, right_file):
#             ext = f.name.rsplit(".", 1)[-1].lower()
#             if ext not in allowed_ext:
#                 context["error"] = "Only JPG, JPEG, or PNG files are allowed."
#                 return render(request, "eye_specialist_check_eye.html", context)
#             if f.size > 10 * 1024 * 1024:
#                 context["error"] = "Each file must be ≤ 10MB."
#                 return render(request, "eye_specialist_check_eye.html", context)
#
#         # 🧠 Start prediction timer
#         t0 = time.time()
#
#         # 🔹 Predict both eyes
#         left_pred = predict_filelike(left_file)
#         right_pred = predict_filelike(right_file)
#
#         # 🔹 If not retinal image
#         if not left_pred["retinal"] and not right_pred["retinal"]:
#             context["error"] = "Neither of the uploaded images appear to be retinal images."
#             return render(request, "eye_specialist_check_eye.html", context)
#
#         # 🔹 Build disease comparison table
#         rows = []
#         for i, name in enumerate(full_names):
#             left_prob = 0.0
#             right_prob = 0.0
#             left_detected = right_detected = False
#
#             if left_pred["probs"] is not None:
#                 left_prob = left_pred["probs"][i]["confidence"]
#                 left_detected = left_pred["probs"][i]["present"]
#
#             if right_pred["probs"] is not None:
#                 right_prob = right_pred["probs"][i]["confidence"]
#                 right_detected = right_pred["probs"][i]["present"]
#
#             rows.append({
#                 "name": name,
#                 "left_detected": left_detected,
#                 "left_conf": round(left_prob * 100, 2),
#                 "right_detected": right_detected,
#                 "right_conf": round(right_prob * 100, 2),
#                 "detected_patient": left_detected or right_detected
#             })
#
#         # 🔹 Determine primary diagnosis
#         diagnosis = "Normal Retina"
#         diag_conf = 1.0
#         for r in rows:
#             if r["detected_patient"] and r["name"] != "Normal Retina":
#                 diagnosis = r["name"]
#                 diag_conf = max(r["left_conf"], r["right_conf"])
#                 break
#
#         # 🔹 Generate description & recommendations
#         if diagnosis == "Normal Retina":
#             description = "Healthy retinal structure with no signs of major eye diseases."
#             recs = [
#                 "Continue routine eye check-ups.",
#                 "Maintain a balanced diet rich in vitamins A & C.",
#                 "Use sunglasses in bright sunlight.",
#                 "Monitor any changes in your vision."
#             ]
#         else:
#             detected_list = [r["name"] for r in rows if r["detected_patient"]]
#             description = f"Detected signs of: {', '.join(detected_list)}. Primary diagnosis: {diagnosis}."
#             recs = [
#                 "Consult an ophthalmologist for a detailed examination.",
#                 "Follow diagnostic or treatment advice promptly.",
#                 "Avoid self-medication.",
#                 "Schedule regular follow-ups to monitor your condition."
#             ]
#
#         # 🧩 Build final context
#         context.update({
#             "diagnosis": diagnosis,
#             "confidence": round(float(diag_conf), 2),
#             "description": description,
#             "recommendations": recs,
#             "analysis_time": round(time.time() - t0, 2),
#             "rows": rows,
#             "left_retinal": left_pred["retinal"],
#             "right_retinal": right_pred["retinal"],
#             "left_retinal_prob": round(left_pred["retinal_prob"] * 100, 2),
#             "right_retinal_prob": round(right_pred["retinal_prob"] * 100, 2)
#         })
#
#     return render(request, "eye_specialist_check_eye.html", context)


#
# import time
# import numpy as np
#
# from django.shortcuts import render
# from django.contrib.auth.decorators import login_required
# from django.views.decorators.cache import never_cache
#
# from .ml_utils import predict, get_affected_eye, CLASS_NAMES, CLASSES, THRESHOLD
# from .gemini_utils import get_disease_summary_and_tips, get_normal_summary
#
#
# @login_required(login_url='login')
# @never_cache
# def eye_specialist_check_eye(request):
#
#     context = {}
#
#     if request.method == "POST":
#
#         left_file = request.FILES.get("left_eye")
#         right_file = request.FILES.get("right_eye")
#
#         if not left_file or not right_file:
#             context["error"] = "Please upload both left and right eye images."
#             return render(request, "eye_specialist_check_eye.html", context)
#
#         allowed_ext = {"jpg", "jpeg", "png"}
#
#         for f in (left_file, right_file):
#
#             ext = f.name.rsplit(".", 1)[-1].lower()
#
#             if ext not in allowed_ext:
#                 context["error"] = "Only JPG, JPEG, or PNG files are allowed."
#                 return render(request, "eye_specialist_check_eye.html", context)
#
#             if f.size > 10 * 1024 * 1024:
#                 context["error"] = "Each file must be ≤ 10MB."
#                 return render(request, "eye_specialist_check_eye.html", context)
#
#         t0 = time.time()
#
#         try:
#
#             # Run model prediction
#             both_p, left_p, right_p = predict(left_file, right_file)
#
#             affected, left_diseases, right_diseases, any_disease = get_affected_eye(
#                 both_p, left_p, right_p
#             )
#
#             order = np.argsort(both_p)[::-1]
#
#             primary_index = order[0]
#             diagnosis = CLASS_NAMES[CLASSES[primary_index]]
#
#             rows = []
#
#             for i in order:
#
#                 code = CLASSES[i]
#                 disease_name = CLASS_NAMES[code]
#
#                 left_detected = left_p[i] > THRESHOLD and code != "N"
#                 right_detected = right_p[i] > THRESHOLD and code != "N"
#
#                 if left_detected and right_detected:
#                     affected_eye = "Both Eyes"
#                 elif left_detected:
#                     affected_eye = "Left Eye"
#                 elif right_detected:
#                     affected_eye = "Right Eye"
#                 else:
#                     affected_eye = "None"
#
#                 rows.append({
#                     "name": disease_name,
#                     "left_detected": left_detected,
#                     "right_detected": right_detected,
#                     "affected_eye": affected_eye,
#                     "detected_patient": left_detected or right_detected
#                 })
#
#             # Gemini AI summary
#             if any_disease:
#
#                 details = {
#                     "Left Eye Diseases": left_diseases,
#                     "Right Eye Diseases": right_diseases
#                 }
#
#                 ai_content = get_disease_summary_and_tips(
#                     diagnosis,
#                     float(both_p[primary_index]) * 100,
#                     affected,
#                     details
#                 )
#
#             else:
#
#                 ai_content = get_normal_summary()
#
#             context.update({
#                 "diagnosis": diagnosis,
#                 "analysis_time": round(time.time() - t0, 2),
#                 "rows": rows,
#                 "ai_content": ai_content
#             })
#
#         except Exception as e:
#
#             context["error"] = f"Prediction failed: {str(e)}"
#
#     return render(request, "eye_specialist_check_eye.html", context)
#


import time
import numpy as np

from django.shortcuts import render
from django.contrib.auth.decorators import login_required
from django.views.decorators.cache import never_cache

from .ml_utils import predict, get_affected_eye, CLASS_NAMES, CLASSES, THRESHOLD
from .gemini_utils import get_disease_summary_and_tips
from .similarity_utils import is_similar_to_retina


@login_required(login_url='login')
@never_cache
def eye_specialist_check_eye(request):

    context = {}

    if request.method == "POST":

        left_file = request.FILES.get("left_eye")
        right_file = request.FILES.get("right_eye")

        if not left_file or not right_file:
            context["error"] = "Please upload both left and right eye images."
            return render(request, "eye_specialist_check_eye.html", context)

        allowed_ext = {"jpg", "jpeg", "png"}

        for f in (left_file, right_file):

            ext = f.name.rsplit(".", 1)[-1].lower()

            if ext not in allowed_ext:
                context["error"] = "Only JPG, JPEG, or PNG files are allowed."
                return render(request, "eye_specialist_check_eye.html", context)

            if f.size > 10 * 1024 * 1024:
                context["error"] = "Each file must be ≤ 10MB."
                return render(request, "eye_specialist_check_eye.html", context)

        # 🔥 Similarity validation
        if not is_similar_to_retina(left_file) or not is_similar_to_retina(right_file):
            context["error"] = "Invalid image. Please upload retinal fundus images."
            return render(request, "eye_specialist_check_eye.html", context)

        # 🔥 Reset file pointer (VERY IMPORTANT)
        left_file.seek(0)
        right_file.seek(0)

        t0 = time.time()

        try:

            both_p, left_p, right_p = predict(left_file, right_file)

            affected, left_diseases, right_diseases, any_disease = get_affected_eye(
                both_p, left_p, right_p
            )

            order = np.argsort(both_p)[::-1]

            primary_index = order[0]
            diagnosis = CLASS_NAMES[CLASSES[primary_index]]
            confidence = float(both_p[primary_index]) * 100

            rows = []

            for i in order:

                code = CLASSES[i]
                disease_name = CLASS_NAMES[code]

                left_detected = left_p[i] > THRESHOLD and code != "N"
                right_detected = right_p[i] > THRESHOLD and code != "N"

                if left_detected and right_detected:
                    affected_eye = "Both Eyes"
                elif left_detected:
                    affected_eye = "Left Eye"
                elif right_detected:
                    affected_eye = "Right Eye"
                else:
                    affected_eye = "None"

                rows.append({
                    "name": disease_name,
                    "left_detected": left_detected,
                    "right_detected": right_detected,
                    "affected_eye": affected_eye,
                    "detected_patient": left_detected or right_detected
                })

            # 🔥 Low confidence warning
            if confidence < 60:
                context["warning"] = "Low confidence result. Please upload a clearer retinal image."

            # 🔥 Gemini only if disease
            if any_disease:
                details = {
                    "Left Eye Diseases": left_diseases,
                    "Right Eye Diseases": right_diseases
                }

                ai_content = get_disease_summary_and_tips(
                    diagnosis,
                    confidence,
                    affected,
                    details
                )
            else:
                ai_content = "Eyes appear normal. Maintain good eye care and regular checkups."

            context.update({
                "diagnosis": diagnosis,
                "analysis_time": round(time.time() - t0, 2),
                "rows": rows,
                "ai_content": ai_content,
                "confidence": round(confidence, 2),

                "left_normal": len(left_diseases) == 0,
                "right_normal": len(right_diseases) == 0
            })

        except Exception as e:
            context["error"] = f"Prediction failed: {str(e)}"

    return render(request, "eye_specialist_check_eye.html", context)


# ==========================================

@login_required(login_url='login')
@never_cache
def eye_specialist_diagnosis(request, user_id):
    user = User.objects.get(id=user_id)
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)

    if request.method == 'POST':
        User_Diagnosis.objects.create(
            USER=user,
            eye_specialist=eye_specialist,
            disease=request.POST['disease'],
            symptom_analysis=request.POST['symptom_analysis'],
            risk_factor=request.POST['risk_factor'],
            severity=request.POST['severity'],
            description=request.POST['description'],
            treatment_suggestions=request.POST['treatment_suggestions'],
            last_updated_date=date.today()
        )
        return redirect('eye_specialist_diagnosis', user_id=user_id)

    diagnosis_list = User_Diagnosis.objects.filter(USER=user).order_by('-last_updated_date')
    return render(request, 'eye_specialist_diagnosis.html', {'diagnosis_list': diagnosis_list, 'user': user})




@login_required(login_url='login')
@never_cache
def eye_specialist_update_diagnosis(request, diagnosis_id):
    diagnosis = get_object_or_404(User_Diagnosis, id=diagnosis_id)
    eye_specialist = Eye_Specialist.objects.get(USER=request.user)

    if request.method == 'POST':
        diagnosis.disease = request.POST['disease']
        diagnosis.symptom_analysis = request.POST['symptom_analysis']
        diagnosis.risk_factor = request.POST['risk_factor']
        diagnosis.severity = request.POST['severity']
        diagnosis.description = request.POST['description']
        diagnosis.treatment_suggestions = request.POST['treatment_suggestions']
        diagnosis.last_updated_date = str(date.today())  # keep as string to match your model
        diagnosis.save()

        return redirect('eye_specialist_diagnosis', user_id=diagnosis.USER.id)

    return render(request, 'eye_specialist_update_diagnosis.html', {'diagnosis': diagnosis})


@login_required(login_url='login')
@never_cache
def eye_specialist_delete_diagnosis(request, id):
    diagnosis = User_Diagnosis.objects.get(id=id)
    user_id = diagnosis.USER.id
    diagnosis.delete()
    return redirect('eye_specialist_diagnosis', user_id=user_id)



# ==========================================

@login_required(login_url='login')
@never_cache
def eye_specialist_prescription(request, booking_id):
    booking = Booking.objects.get(id=booking_id)

    if request.method == 'POST':
        Prescription.objects.create(
            booking=booking,
            analysis=request.POST['analysis'],
            medicine=request.POST['medicine'],
            description=request.POST['description'],
            date=date.today()
        )
        return redirect('eye_specialist_prescription', booking_id=booking_id)

    prescriptions = Prescription.objects.filter(booking=booking).order_by('-date')
    return render(request, 'eye_specialist_prescription.html', {'prescriptions': prescriptions, 'booking': booking})


@login_required(login_url='login')
@never_cache
def eye_specialist_update_prescription(request, pres_id):
    pres = Prescription.objects.get(id=pres_id)
    if request.method == 'POST':
        pres.analysis = request.POST['analysis']
        pres.medicine = request.POST['medicine']
        pres.description = request.POST['description']
        pres.date = date.today()
        pres.save()
        return redirect('eye_specialist_prescription', booking_id=pres.booking.id)
    return render(request, 'eye_specialist_update_prescription.html', {'pres': pres})


@login_required(login_url='login')
@never_cache
def eye_specialist_delete_prescription(request, id):
    pres = Prescription.objects.get(id=id)
    booking_id = pres.booking.id
    pres.delete()
    return redirect('eye_specialist_prescription', booking_id=booking_id)


@login_required(login_url='login')
@never_cache
def eye_specialist_diet_plan(request, booking_id):
    booking = Booking.objects.get(id=booking_id)

    if request.method == 'POST':
        Diet_Plan.objects.create(
            booking=booking,
            diet_type=request.POST['diet_type'],
            diet_details=request.POST['diet_details'],
            description=request.POST['description'],
            date=date.today()
        )
        return redirect('eye_specialist_diet_plan', booking_id=booking_id)

    diet_plans = Diet_Plan.objects.filter(booking=booking).order_by('-date')
    return render(request, 'eye_specialist_diet_plan.html', {'diet_plans': diet_plans, 'booking': booking})

@login_required(login_url='login')
@never_cache
def eye_specialist_update_diet_plan(request, diet_id):
    diet = Diet_Plan.objects.get(id=diet_id)
    if request.method == 'POST':
        diet.diet_type = request.POST['diet_type']
        diet.diet_details = request.POST['diet_details']
        diet.description = request.POST['description']
        diet.date = date.today()
        diet.save()
        return redirect('eye_specialist_diet_plan', booking_id=diet.booking.id)
    return render(request, 'eye_specialist_update_diet_plan.html', {'diet': diet})

@login_required(login_url='login')
@never_cache
def eye_specialist_delete_diet_plan(request, id):
    diet = Diet_Plan.objects.get(id=id)
    booking_id = diet.booking.id
    diet.delete()
    return redirect('eye_specialist_diet_plan', booking_id=booking_id)


@login_required(login_url='login')
@never_cache
def eye_specialist_view_notifications(request):

    eye_specialist = Eye_Specialist.objects.get(USER=request.user)
    notifications = Notification.objects.filter(eye_specialist=eye_specialist).order_by('-date')
    return render(request, 'eye_specialist_view_notifications.html', {'notifications': notifications})



# ==============================================================================================================



@csrf_exempt
def store_register(request):
    if request.method=='POST':
        username=request.POST['username']
        password=request.POST['password']
        store_name=request.POST['store_name']
        phone=request.POST['phone']
        email=request.POST['email']
        place=request.POST['place']
        proof=request.FILES['proof']
        latitude=request.POST['latitude']
        longitude=request.POST['longitude']


        if User.objects.filter(username=username).exists():
            messages.error(request,'username already exists!')
            return redirect('store_register')

        user=User.objects.create_user(
            username=username,
            password=password
        )
        user.save()

        group=Group.objects.get(name='store')
        user.groups.add(group)

        store=Store.objects.create(
            USER=user,
            store_name=store_name,
            phone=phone,
            email=email,
            place=place,
            proof=proof,
            latitude=latitude,
            longitude=longitude
        )
        store.save()
        messages.success(request,'Registration successful. Please wait for approval.')
        return redirect('login')

    return render(request,'store_register.html')


@login_required(login_url='login')
@never_cache
def store_home(request):
    return render(request, 'store_home.html')



@login_required(login_url='login')
@never_cache
def store_profile(request):
    store = Store.objects.get(USER=request.user)
    return render(request, 'store_profile.html', {'store': store})



@login_required(login_url='login')
@never_cache
def store_edit_profile(request):
    store = Store.objects.get(USER=request.user)

    if request.method == 'POST':
        store.store_name = request.POST['store_name']
        store.phone = request.POST['phone']
        store.email = request.POST['email']
        store.place = request.POST['place']
        store.latitude = request.POST['latitude']
        store.longitude = request.POST['longitude']


        if 'proof' in request.FILES:
            store.proof = request.FILES['proof']

        store.save()
        messages.success(request, 'Profile updated successfully.')
        return redirect('store_profile')

    return render(request, 'store_edit_profile.html', {'store': store})



@login_required(login_url='login')
@never_cache
def store_add_product(request):
    store = Store.objects.get(USER=request.user)
    categories = Category.objects.all()

    if request.method == 'POST':
        category_id = request.POST['category']
        product_name = request.POST['product_name']
        description = request.POST['description']
        price = request.POST['price']
        stock = request.POST['stock']
        image = request.FILES['image']

        category = Category.objects.get(id=category_id)

        Product.objects.create(
            store=store,
            category=category,
            product_name=product_name,
            description=description,
            image=image,
            price=price,
            stock=stock,
            date=date.today()
        )

        messages.success(request, 'Product added successfully!')
        return redirect('store_view_product')

    return render(request, 'store_add_product.html', {
        'categories': categories
    })



@login_required(login_url='login')
@never_cache
def store_view_product(request):
    store = Store.objects.get(USER=request.user)
    products = Product.objects.filter(store=store).select_related('category').order_by('-id')

    return render(request, 'store_view_product.html', {'products': products})


from django.shortcuts import render, redirect, get_object_or_404
from django.contrib import messages
from django.contrib.auth.decorators import login_required
from django.views.decorators.cache import never_cache
from datetime import date
from .models import Store, Category, Product

# -----------------------------
# Add Product
# -----------------------------
@login_required(login_url='login')
@never_cache
def store_add_product(request):
    store = Store.objects.get(USER=request.user)
    categories = Category.objects.all()

    if request.method == 'POST':
        category_id = request.POST['category']
        product_name = request.POST['product_name']
        description = request.POST['description']
        price = request.POST['price']
        stock = request.POST['stock']
        image = request.FILES['image']

        category = Category.objects.get(id=category_id)

        Product.objects.create(
            store=store,
            category=category,
            product_name=product_name,
            description=description,
            image=image,
            price=price,
            stock=stock,
            date=date.today()
        )

        messages.success(request, 'Product added successfully!')
        return redirect('store_view_product')

    return render(request, 'store_add_product.html', {'categories': categories})


@login_required(login_url='login')
@never_cache
def store_view_product(request):
    store = Store.objects.get(USER=request.user)
    products = Product.objects.filter(store=store).select_related('category').order_by('-id')

    # attach ratings and average directly to each product
    for product in products:
        product.ratings = Rating.objects.filter(product=product)
        avg = product.ratings.aggregate(avg=Avg('rating'))['avg'] or 0
        product.average_rating = round(float(avg), 1)

    return render(request, 'store_view_product.html', {'products': products})




@login_required(login_url='login')
@never_cache
def store_edit_product(request, id):
    store = Store.objects.get(USER=request.user)
    product = Product.objects.get( id=id, store=store)
    categories = Category.objects.all()

    if request.method == 'POST':
        category_id = request.POST['category']
        product_name = request.POST['product_name']
        description = request.POST['description']
        price = request.POST['price']
        stock = request.POST['stock']
        image = request.FILES.get('image')

        category = Category.objects.get(id=category_id)

        product.category = category
        product.product_name = product_name
        product.description = description
        product.price = price
        product.stock = stock
        if image:
            product.image = image
        product.save()

        messages.success(request, 'Product updated successfully!')
        return redirect('store_view_product')

    return render(request, 'store_edit_product.html', {'product': product,'categories': categories})



@login_required(login_url='login')
@never_cache
def store_delete_product(request, id):
    store = Store.objects.get(USER=request.user)
    product = get_object_or_404(Product, id=id, store=store)
    product.delete()
    messages.success(request, 'Product deleted successfully!')
    return redirect('store_view_product')




@login_required(login_url='login')
@never_cache
def store_view_all_orders(request):
    store = Store.objects.get(USER=request.user)

    orders = Orders.objects.filter(product__store=store).select_related('product', 'user').order_by('id')
    for order in orders:
        order.user_profile = UserProfile.objects.filter(USER=order.user).first()
        order.payment = Payment_Products.objects.filter(order_master=order).first()

    return render(request, 'store_view_all_orders.html', {'orders': orders})




@login_required(login_url='login')
@never_cache
def store_send_complaints(request):
    if request.method=='POST':
        complaint_text=request.POST['complaint']
        Complaint.objects.create(
            user=request.user,
            complaint_text=complaint_text,
            date=date.today()
        )
        return redirect('store_send_complaints')

    complaints = Complaint.objects.filter(user=request.user).order_by('-date')
    return render(request, 'store_send_complaints.html', {'complaints': complaints})



# ================== USER ============================================================================


@csrf_exempt
def user_register(request):
    if request.method=='POST':
        username=request.POST['username']
        password=request.POST['password']
        first_name=request.POST['first_name']
        last_name=request.POST['last_name']
        email=request.POST['email']
        phone=request.POST['phone']
        place=request.POST['place']
        gender=request.POST['gender']
        age=request.POST['age']
        profile_photo=request.POST['profile_photo']

        if User.objects.filter(username=username).exists():
            return JsonResponse({'status': 'error', 'message': 'username already taken'})

        user=User.objects.create_user(username=username,password=password)
        group=Group.objects.get(name='user')
        user.groups.add(group)
        user.save()

        date_str = datetime.now().strftime('%Y%m%d-%H%M%S')
        img_data = base64.b64decode(profile_photo)
        filename = f"D:/Riss_Projects_2025-26/Vidya/EYE VISION CARE/media/{date_str}.jpg"
        with open(filename, "wb") as fh:
            fh.write(img_data)

        path = f"/media/{date_str}.jpg"

        # Save profile
        obj = UserProfile()
        obj.USER = user
        obj.first_name = first_name
        obj.last_name = last_name
        obj.email = email
        obj.profile_photo = path
        obj.place = place
        obj.phone = phone
        obj.gender = gender
        obj.age = age
        obj.date_registered=date.today()

        obj.save()

        return JsonResponse({'status': 'ok'})
    else:
        return JsonResponse({'status': 'error', 'message': 'Invalid request'}, status=400)



@csrf_exempt
def user_login(request):
    if request.method == 'POST':
        username = request.POST['username']
        password = request.POST['password']
        print(request.POST)
        a = User.objects.filter(username=username).first()

        if a is None:
            return JsonResponse({'status': 'error', 'message': 'Incorrect username'})

        user = authenticate(request, username=username, password=password)
        print(user)

        if user is not None:
            if user.groups.filter(name='user').exists():
                return JsonResponse({'status': 'ok', 'lid': str(user.id)})
            else:
                return JsonResponse({'status': 'error', 'message': 'User not allowed'})
        else:
            return JsonResponse({'status': 'error', 'message': 'Incorrect password'})

    return JsonResponse({'status': 'error', 'message': 'Invalid request'})




def logout_user(request):
    logout(request)
    return JsonResponse({'status': 'ok', 'message': 'Logged out successfully'})



@csrf_exempt
def viewprofile(request):
    lid = request.POST['lid']

    data = UserProfile.objects.get(USER=lid)
    print(data.first_name,data.email,data.place,data.age)
    return JsonResponse({'status': 'ok',
                         'username':data.USER.username,
                         'first_name':data.first_name,
                         'last_name': data.last_name,
                         'profile_photo':data.profile_photo,
                         'phone':data.phone,
                         'gender':data.gender,
                         'email':data.email,
                         'place': data.place,
                         'age':data.age,
                         'date_registered': data.date_registered,

                         }

                        )


@csrf_exempt
def editprofile(request):
    lid = request.POST.get('lid')

    user = User.objects.get(id=lid)
    profile = UserProfile.objects.get(USER=user)

    user.username = request.POST.get('username', user.username)
    password = request.POST.get('password', None)
    if password:
        user.set_password(password)
    user.save()


    profile.first_name = request.POST.get('first_name', profile.first_name)
    profile.last_name = request.POST.get('last_name', profile.last_name)
    profile.email = request.POST.get('email', profile.email)
    profile.phone = request.POST.get('phone', profile.phone)
    profile.place = request.POST.get('place', profile.place)
    profile.gender = request.POST.get('gender', profile.gender)
    profile.age = request.POST.get('age', profile.age)



    profile_photo = request.POST.get('profile_photo', '').strip()
    if profile_photo and not profile_photo.startswith("http"):
        date_str = datetime.now().strftime('%Y%m%d-%H%M%S')
        img_data = base64.b64decode(profile_photo)
        filename = f"{date_str}.jpg"
        file_path = f"D:/Riss_Projects_2025-26/Vidya/EYE VISION CARE/media/{filename}"
        os.makedirs(os.path.dirname(file_path), exist_ok=True)
        with open(file_path, "wb") as fh:
            fh.write(img_data)
        profile.profile_photo = f"/media/{filename}"


    profile.save()

    return JsonResponse({'status': 'ok', 'message': 'Profile updated successfully'})


# ===================================================================================================



@csrf_exempt
def update_location(request):
    if request.method == 'POST':

        data = request.POST
        lid = data.get('lid')
        latitude = data.get('latitude')
        longitude = data.get('longitude')


        if not all([lid, latitude, longitude]):
            return JsonResponse({'status': 'error', 'message': 'Missing required fields'}, status=400)

            user = User.objects.get(id=lid)
            user_profile = UserProfile.objects.get(USER=user)

        user_profile.latitude = latitude
        user_profile.longitude = longitude
        user_profile.save()

        return JsonResponse({'status': 'ok', 'message': 'Location updated successfully'})




import re
import math

def to_float(value):
    """Extract numeric part and convert to float safely."""
    if value is None:
        return 0.0
    if isinstance(value, (int, float)):
        return float(value)

    match = re.search(r'[-+]?\d*\.\d+|\d+', str(value))
    return float(match.group()) if match else 0.0

def calculate_distance(lat1, lon1, lat2, lon2):

    lat1, lon1, lat2, lon2 = map(to_float, [lat1, lon1, lat2, lon2])

    lat1, lon1, lat2, lon2 = map(math.radians, [lat1, lon1, lat2, lon2])
    dlat = lat2 - lat1
    dlon = lon2 - lon1
    a = math.sin(dlat / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon / 2) ** 2
    c = 2 * math.asin(math.sqrt(a))
    r = 6371
    return c * r




@csrf_exempt
def user_view_eye_specialist(request):
    if request.method == 'POST':
        search_name = request.POST.get('search', '').strip().lower()
        user_lat = request.POST.get('latitude')
        user_lon = request.POST.get('longitude')
        distance_km = request.POST.get('distance_km')
        nearest = request.POST.get('nearest', 'false')

        specialists = Eye_Specialist.objects.filter(approval_status='approved')

        # 1. Search by name
        if search_name:
            specialists = specialists.filter(name__icontains=search_name)

        # 2. Filter nearest specialists
        if nearest == 'true' and user_lat and user_lon:
            distance_km = float(distance_km or 5)  # default 5 km if not provided
            nearby_specialists = []
            for s in specialists:
                dist = calculate_distance(user_lat, user_lon, s.latitude, s.longitude)
                if dist <= distance_km:
                    nearby_specialists.append({
                        'id': s.id,
                        'name': s.name,
                        'qualification': s.qualification,
                        'phone': s.phone,
                        'place': s.place,
                        'email': s.email,
                        'latitude': str(s.latitude),
                        'longitude': str(s.longitude),
                        'consultation_fees': s.consultation_fees,
                        'proof': s.proof.url if s.proof else '',
                        'distance_km': round(dist, 2)
                    })
            nearby_specialists.sort(key=lambda x: x['distance_km'])
            return JsonResponse({'status': 'ok', 'data': nearby_specialists})

        # 3. If no nearest filtering, return all (or search by name only)
        data = []
        for s in specialists:
            data.append({
                'id': s.id,
                'name': s.name,
                'qualification': s.qualification,
                'phone': s.phone,
                'place': s.place,
                'email': s.email,
                'latitude': str(s.latitude),
                'longitude': str(s.longitude),
                'consultation_fees': s.consultation_fees,
                'proof': s.proof.url if s.proof else ''
            })
        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})



@csrf_exempt
def user_view_consultation_schedule(request):
    if request.method == 'POST':
        specialist_id = request.POST.get('specialist_id')

        schedules = ConsultationSchedule.objects.filter(eye_specialist__id=specialist_id)

        if not schedules.exists():
            return JsonResponse({'status': 'no_data', 'message': 'No consultation schedule found'})

        # Sort schedules by weekday
        day_order = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
        schedules = sorted(schedules, key=lambda x: day_order.index(x.day))

        data = []
        for c in schedules:
            data.append({
                'id': c.id,
                'name': c.eye_specialist.name,
                'day': c.day,
                'start_time': c.start_time,
                'end_time': c.end_time,
            })

        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})




@csrf_exempt
def user_book_appointment(request):
    if request.method == 'POST':
        user_id = request.POST['user_id']
        schedule_id = request.POST['schedule_id']
        description = request.POST.get('description', '')

        user = User.objects.get(id=user_id)
        schedule = ConsultationSchedule.objects.get(id=schedule_id)
        existing_booking = Booking.objects.filter(user=user, consultation_schedule=schedule).first()
        if existing_booking:
            return JsonResponse({'status': 'error', 'message': 'You have already booked this appointment'})

        booking = Booking.objects.create(
            user=user,
            consultation_schedule=schedule,
            description=description,
            booking_status='pending',
            payment_status='pending',
            created_at=date.today().strftime('%Y-%m-%d ')
        )

        return JsonResponse({'status': 'ok', 'message': 'Appointment booked successfully', 'booking_id': booking.id})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})



@csrf_exempt
def user_view_booking_details(request):
    if request.method == 'POST':
        user_id = request.POST.get('lid')
        bookings = Booking.objects.filter(user_id=user_id).order_by('-created_at')

        if not bookings.exists():
            return JsonResponse({'status': 'no_data', 'message': 'No bookings found'})

        data = []
        for b in bookings:
            schedule = b.consultation_schedule
            eye_specialist = schedule.eye_specialist if schedule else None
            consultation_fee = eye_specialist.consultation_fees if eye_specialist else None
            data.append({
                'id': b.id,
                'description': b.description,
                'booking_status': b.booking_status,
                'payment_status': b.payment_status,
                'created_at': str(b.created_at),
                'consultation_schedule_id': schedule.id if schedule else None,
                'specialist_id': eye_specialist.id if eye_specialist else None,
                'specialist_name': eye_specialist.name if eye_specialist else None,
                'day': schedule.day if schedule else None,
                'start_time': schedule.start_time if schedule else None,
                'end_time': schedule.end_time if schedule else None,
                'consultation_fee': consultation_fee,
            })

        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})





@csrf_exempt
def user_booking_payment(request):
    if request.method == 'POST':
        lid = request.POST.get('lid')
        booking_id = request.POST.get('booking_id')

        booking = Booking.objects.get(id=booking_id, user_id=lid)


        if booking.payment_status == 'paid':
            return JsonResponse({'status': 'already_paid', 'message': 'You already paid for this booking!'})


        consultation_fee = booking.consultation_schedule.eye_specialist.consultation_fees

        BookingPayment.objects.create(
            booking=booking,
            amount=consultation_fee,
            date=date.today(),
            booking_status='completed'
        )


        booking.payment_status = 'paid'
        booking.save()

        return JsonResponse({'status': 'ok', 'message': 'Payment successful!', 'amount_paid': consultation_fee})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})


# ==================== chat ========================================================================



import json
from django.db.models import Q


@login_required(login_url='login')
@never_cache
def eye_specialist_chat(request, id):
    user = UserProfile.objects.get(USER_id=id)
    eye_specialist = request.session['user_id']
    print(user.USER_id,eye_specialist)
    return render(request,'eye_specialist_chat.html',{'user':user, 'eye_specialist':eye_specialist})

@login_required(login_url='login')
@never_cache
@csrf_exempt
def eye_specialist_view_chat(request):
    if request.method == 'POST':
        data = json.loads(request.body)
        eye_specialist_id = int(data.get('eye_specialist_id'))
        user_id = int(data.get('user_id'))

        chats = Chat_new.objects.filter(
            Q(FROM_ID_id=eye_specialist_id, TO_ID_id=user_id) |
            Q(FROM_ID_id=user_id, TO_ID_id=eye_specialist_id)
        ).order_by('id')

        message_list = [{
            'id': msg.id,
            'from': msg.FROM_ID_id,
            'to': msg.TO_ID_id,
            'message': msg.message,
            'timestamp': msg.date
        } for msg in chats]

        return JsonResponse({'status': 'ok', 'messages': message_list})
    return JsonResponse({'status': 'error', 'message': 'POST required'})

@csrf_exempt
def eye_specialist_send_chat(request):
    try:
        data = json.loads(request.body.decode('utf-8'))
        eye_specialist_id = int(data.get('eye_specialist_id'))
        user_id = int(data.get('user_id'))
        message = data.get('message')

        if not User.objects.filter(pk=eye_specialist_id).exists():
            return JsonResponse({'status': 'error', 'message': 'Invalid teacher ID'})
        if not User.objects.filter(pk=user_id).exists():
            return JsonResponse({'status': 'error', 'message': 'Invalid user ID'})

        chat_obj = Chat_new.objects.create(
            FROM_ID_id=eye_specialist_id,
            TO_ID_id=user_id,
            message=message,
            date=datetime.today()
        )
        return JsonResponse({'status': 'ok', 'message_id': chat_obj.id})
    except Exception as e:
        return JsonResponse({'status': 'error', 'message': str(e)})


from datetime import datetime

@csrf_exempt
def user_send_chat(request):

    from_id = request.POST['from_id']
    specialist_id = request.POST['to_id']
    message = request.POST['message']

    eye_specialist = Eye_Specialist.objects.get(id=int(specialist_id))
    to_id = eye_specialist.USER_id

    Chat_new.objects.create(
        message=message,
        FROM_ID_id=from_id,
        TO_ID_id=to_id,
        date=date.today().strftime("%Y-%m-%d %H:%M:%S")
    )

    return JsonResponse({"status": "ok"})


def user_view_chat(request):
    from_id = request.POST['from_id']
    specialist_id = request.POST['to_id']
    # print(specialist_id.name)
    eye_specialist = Eye_Specialist.objects.get(id=specialist_id)
    print(eye_specialist.name)
    to_id = eye_specialist.USER_id
    print(to_id)

    res = Chat_new.objects.filter(
        Q(FROM_ID_id=from_id, TO_ID_id=to_id) |
        Q(FROM_ID_id=to_id, TO_ID_id=from_id)
    ).order_by('id')

    l = []
    for i in res:
        l.append({
            "id": i.id,
            "msg": i.message,
            "to": i.TO_ID_id,
            "from": i.FROM_ID_id,   # ✅ fixed (was wrong earlier)
            "date": str(i.date)
        })

    return JsonResponse({"status": "ok", "data": l, "toid": to_id})


# ============================================

@csrf_exempt
def user_view_prescriptions(request):
    if request.method == 'POST':
        booking_id = request.POST.get('booking_id')
        prescriptions = Prescription.objects.filter(booking_id=booking_id)

        if not prescriptions.exists():
            return JsonResponse({'status': 'no_data', 'message': 'No prescriptions found'})

        data = []
        for p in prescriptions:
            data.append({
                'id': p.id,
                'analysis': p.analysis,
                'medicine': p.medicine,
                'description': p.description,
                'date': p.date,
            })

        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})


@csrf_exempt
def user_view_diet_plans(request):
    if request.method == 'POST':
        booking_id = request.POST.get('booking_id')
        diet_plans = Diet_Plan.objects.filter(booking_id=booking_id)

        if not diet_plans.exists():
            return JsonResponse({'status': 'no_data', 'message': 'No diet plans found'})

        data = []
        for d in diet_plans:
            data.append({
                'id': d.id,
                'diet_type': d.diet_type,
                'diet_details': d.diet_details,
                'description': d.description,
                'date': d.date,
            })

        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})





@csrf_exempt
def user_view_diagnosis(request):
    if request.method == 'POST':
        user_id = request.POST.get('user_id')

        diagnoses = User_Diagnosis.objects.filter(USER_id=user_id).order_by('-last_updated_date')

        if not diagnoses.exists():
            return JsonResponse({'status': 'no_data', 'message': 'No diagnosis records found'})

        data = []
        for d in diagnoses:
            data.append({
                'id': d.id,
                'eye_specialist': d.eye_specialist.name if d.eye_specialist else None,
                'disease': d.disease,
                'symptom_analysis': d.symptom_analysis,
                'risk_factor': d.risk_factor,
                'severity': d.severity,
                'description': d.description,
                'treatment_suggestions': d.treatment_suggestions,
                'last_updated_date': d.last_updated_date,
            })

        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})



#
#
# import google.generativeai as genai
# import json
#
# GOOGLE_API_KEY = 'AIzaSyD3T4jvOPYo0_dEBPqOTF2IipCTpEegDUA'
# genai.configure(api_key=GOOGLE_API_KEY)
#
# model = None
# for m in genai.list_models():
#     if 'generateContent' in m.supported_generation_methods:
#         print(m.name)
#         model = genai.GenerativeModel("gemini-2.5-flash")
#         break
#
#
# def generate_gemini_response(prompt):
#     system_instruction = (
#         "You are a compassionate and knowledgeable virtual health assistant. "
#         "Your purpose is to help patients by answering their questions clearly and safely. "
#         "You can explain about general health, symptoms, medicines, treatments, lifestyle improvements, "
#         "and when to consult a doctor. Always be kind, empathetic, and reassuring. "
#         "Do not provide a medical diagnosis or prescribe specific drugs. "
#         "If a question is serious or urgent, advise the user to consult a certified healthcare professional."
#     )
#
#     final_prompt = f"{system_instruction}\n\nPatient: {prompt}\nAssistant:"
#     response = model.generate_content(final_prompt)
#     return response.text if response else "Sorry, I couldn’t generate a response right now."
#
#
# @csrf_exempt
# def chatbot(request):
#     if request.method == 'POST':
#         data = json.loads(request.body)
#         user_message = data.get('message', '')
#         gemini_response = generate_gemini_response(user_message)
#         return JsonResponse({'response': gemini_response})
#     return JsonResponse({'error': 'Invalid request'}, status=400)




import google.generativeai as genai
import json
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt

GOOGLE_API_KEY = 'AIzaSyBGVQeYu945WxiLf4ySscSoAt5WSJYFn9U'
genai.configure(api_key=GOOGLE_API_KEY)

model = genai.GenerativeModel("gemini-1.5-flash")

def generate_gemini_response(prompt):
    system_instruction = (
        "You are a compassionate and knowledgeable virtual health assistant. "
        "Your purpose is to help patients by answering their questions clearly and safely. "
        "You can explain about general health, symptoms, medicines, treatments, lifestyle improvements, "
        "and when to consult a doctor. Always be kind, empathetic, and reassuring. "
        "Do not provide a medical diagnosis or prescribe specific drugs. "
        "If a question is serious or urgent, advise the user to consult a certified healthcare professional."
    )

    final_prompt = f"{system_instruction}\n\nPatient: {prompt}\nAssistant:"
    response = model.generate_content(final_prompt)
    return response.text if response else "Sorry, I couldn’t generate a response right now."

@csrf_exempt
def chatbot(request):
    if request.method == 'POST':
        data = json.loads(request.body)
        user_message = data.get('message', '')
        gemini_response = generate_gemini_response(user_message)
        return JsonResponse({'response': gemini_response})
    return JsonResponse({'error': 'Invalid request'}, status=400)

# ========================================================



def to_float(value):
    if value is None:
        return 0.0
    if isinstance(value, (int, float)):
        return float(value)
    match = re.search(r'[-+]?\d*\.\d+|\d+', str(value))
    return float(match.group()) if match else 0.0

def calculate_distance(lat1, lon1, lat2, lon2):
    lat1, lon1, lat2, lon2 = map(to_float, [lat1, lon1, lat2, lon2])
    lat1, lon1, lat2, lon2 = map(math.radians, [lat1, lon1, lat2, lon2])
    dlat = lat2 - lat1
    dlon = lon2 - lon1
    a = math.sin(dlat / 2)**2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon / 2)**2
    c = 2 * math.asin(math.sqrt(a))
    r = 6371  # Earth radius in kilometers
    return c * r


@csrf_exempt
def user_view_store(request):
    if request.method == 'POST':
        user_lat = request.POST.get('latitude')
        user_lon = request.POST.get('longitude')
        distance_limit = request.POST.get('distance_km')  # optional filter

        if not user_lat or not user_lon:
            return JsonResponse({'status': 'error', 'message': 'Missing latitude or longitude'})

        stores = Store.objects.filter(approval_status='approved')
        result_data = []

        for s in stores:
            if not s.latitude or not s.longitude:
                continue  # skip invalid coordinates

            dist = calculate_distance(user_lat, user_lon, s.latitude, s.longitude)

            # ✅ filter by distance only if limit provided (like 5 km)
            if distance_limit and dist > float(distance_limit):
                continue

            result_data.append({
                'store_id': s.id,
                'store_name': s.store_name,
                'phone': s.phone,
                'email': s.email,
                'place': s.place,
                'latitude': s.latitude,
                'longitude': s.longitude,
                'proof': s.proof.url if s.proof else '',
                'distance_km': round(dist, 2),
            })

        # sort by distance
        result_data.sort(key=lambda x: x['distance_km'])

        if not result_data:
            return JsonResponse({'status': 'error', 'message': 'No nearby stores found'})

        return JsonResponse({'status': 'ok', 'data': result_data})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})




@csrf_exempt
def user_view_products(request):
    if request.method == 'POST':
        store_id = request.POST.get('store_id')
        search_query = request.POST.get('search', '').lower().strip()

        if not store_id:
            return JsonResponse({'status': 'error', 'message': 'Store ID required'})

        store = Store.objects.filter(id=store_id).first()
        if not store:
            return JsonResponse({'status': 'error', 'message': 'Store not found'})

        products = Product.objects.filter(store=store)
        if search_query:
            products = products.filter(
                product_name__icontains=search_query
            ) | products.filter(
                category__category_name__icontains=search_query
            )

        product_list = []
        for p in products:
            product_list.append({
                'id': p.id,
                'product_name': p.product_name,
                'description': p.description,
                'price': p.price,
                'stock': p.stock,
                'date': p.date,
                'category': p.category.category_name if p.category else '',
                'store_name': p.store.store_name if p.store else '',
                'image': p.image.url if p.image else '',
            })

        if product_list:
            return JsonResponse({'status': 'ok', 'data': product_list})
        else:
            return JsonResponse({'status': 'error', 'message': 'No products found for this store'})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})




# @csrf_exempt
# def user_add_to_cart(request):
#     if request.method == 'POST':
#         user_id = request.POST.get('user_id')
#         product_id = request.POST.get('product_id')
#         quantity = request.POST.get('quantity', 1)
#
#         user = User.objects.filter(id=user_id).first()
#         if not user:
#             return JsonResponse({'status': 'error', 'message': f'User not found for ID {user_id}'})
#
#         product = Product.objects.filter(id=product_id).first()
#
#         existing_cart = Cart.objects.filter(USER=user, product=product, status="in-cart").first()
#
#         if existing_cart:
#             existing_cart.quantity += int(quantity)
#             existing_cart.save()
#             return JsonResponse({'status': 'ok', 'message': 'Product quantity updated in cart'})
#         else:
#             Cart.objects.create(
#                 USER=user,
#                 product=product,
#                 quantity=quantity,
#                 date=datetime.now().strftime("%Y-%m-%d"),
#                 status="in-cart"
#             )
#             return JsonResponse({'status': 'ok', 'message': 'Product added to cart successfully'})
#
#     return JsonResponse({'status': 'error', 'message': 'Invalid request method'})


@csrf_exempt
def user_add_to_cart(request):
    if request.method == 'POST':
        user_id = request.POST.get('user_id')
        product_id = request.POST.get('product_id')
        quantity = int(request.POST.get('quantity', 1))

        user = User.objects.filter(id=user_id).first()
        if not user:
            return JsonResponse({'status': 'error', 'message': f'User not found for ID {user_id}'})

        product = Product.objects.filter(id=product_id).first()
        if not product:
            return JsonResponse({'status': 'error', 'message': 'Product not found'})

        stock = int(product.stock)

        if quantity > stock:
            return JsonResponse({'status': 'error', 'message': f'Only {stock} item(s) available'})

        existing_cart = Cart.objects.filter(USER=user, product=product, status="in-cart").first()

        if existing_cart:
            existing_cart.quantity += quantity
            existing_cart.save()
        else:
            Cart.objects.create(
                USER=user,
                product=product,
                quantity=quantity,
                date=datetime.now().strftime("%Y-%m-%d"),
                status="in-cart"
            )

        product.stock = str(stock - quantity)
        product.save()

        return JsonResponse({'status': 'ok', 'message': 'Product added to cart successfully'})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})

@csrf_exempt
def user_view_cart(request):
    if request.method == 'POST':
        user_id = request.POST.get('user_id')

        user = User.objects.filter(id=user_id).first()
        cart_items = Cart.objects.filter(USER=user, status="in-cart")

        if not cart_items.exists():
            return JsonResponse({'status': 'error', 'message': 'Cart is empty'})

        cart_list = []
        total_amount = 0.0
        total_quantity = 0

        for item in cart_items:

            price = float(item.product.price)
            quantity = int(item.quantity)
            subtotal = price * quantity
            total_amount += subtotal
            total_quantity += quantity

            cart_list.append({
                'cart_id': item.id,
                'product_id': item.product.id,
                'product_name': item.product.product_name,
                'price': price,
                'quantity': quantity,
                'subtotal': subtotal,
                'image': item.product.image.url if item.product.image else '',
                'date': item.date,
            })

        return JsonResponse({
            'status': 'ok',
            'data': cart_list,
            'total_amount': total_amount
        })

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})

@csrf_exempt
def user_remove_from_cart(request):
    if request.method == 'POST':
        cart_id = request.POST.get('cart_id')
        cart_item = Cart.objects.filter(id=cart_id).first()
        cart_item.delete()
        return JsonResponse({'status': 'ok', 'message': 'Item removed from cart'})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})

@csrf_exempt
def user_checkout_details(request):
    if request.method == 'POST':
        cart_id = request.POST.get('cart_id')

        cart_item = Cart.objects.filter(id=cart_id, status="in-cart").first()
        if not cart_item:
            return JsonResponse({'status': 'error', 'message': 'Cart not found or already purchased'})

        unit_price = float(cart_item.product.price)
        total_price = unit_price * cart_item.quantity

        data = {
            'product_name': cart_item.product.product_name,
            'description': cart_item.product.description,
            'price': str(total_price),  # total price
            'unit_price': str(cart_item.product.price),  # optional
            'image': cart_item.product.image.url if cart_item.product.image else '',
            'quantity': cart_item.quantity,
        }

        return JsonResponse({'status': 'ok', 'data': data})

    return JsonResponse({'status': 'error', 'message': 'POST request required'})


@csrf_exempt
def user_buy_product(request):
    if request.method == 'POST':
        cart_id = request.POST.get('cart_id')
        address = request.POST.get('address')
        payment_id = request.POST.get('payment_id')

        cart_item = Cart.objects.filter(id=cart_id, status="in-cart").first()
        if not cart_item:
            return JsonResponse({'status':'error', 'message':'Cart not found or already purchased'})

        total_price = float(cart_item.product.price) * cart_item.quantity

        order = Orders.objects.create(
            product=cart_item.product,
            user=cart_item.USER,
            cart=cart_item,
            date=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
            address=address,
            status='paid'
        )

        cart_item.status = 'order-placed'
        cart_item.save()

        Payment_Products.objects.create(
            order_master=order,
            amount=str(total_price),
            date=datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        )

        return JsonResponse({'status':'ok', 'message':'Payment successful, order placed'})

    return JsonResponse({'status':'error', 'message':'POST request required'})


@csrf_exempt
def user_buy_all_products(request):
    if request.method == 'POST':
        user_id = request.POST.get('user_id')
        address = request.POST.get('address')
        payment_id = request.POST.get('payment_id')

        user = User.objects.filter(id=user_id).first()
        if not user:
            return JsonResponse({'status':'error','message':'User not found'})

        cart_items = Cart.objects.filter(USER=user, status="in-cart")
        if not cart_items.exists():
            return JsonResponse({'status':'error','message':'No items in cart'})

        for item in cart_items:
            order = Orders.objects.create(
                product=item.product,
                user=user,
                cart=item,
                date=datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
                address=address,
                status='paid'
            )

            item.status = 'order-placed'
            item.save()


            total_amount = float(item.product.price) * item.quantity

            Payment_Products.objects.create(
                order_master=order,
                amount=str(total_amount),
                date=datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            )

        return JsonResponse({'status':'ok','message':'All products purchased successfully'})

    return JsonResponse({'status':'error','message':'POST request required'})


@csrf_exempt
def user_view_orders(request):
    if request.method == 'POST':
        user_id = request.POST.get('user_id')

        user = User.objects.filter(id=user_id).first()
        if not user:
            return JsonResponse({'status': 'error', 'message': 'User not found'})

        orders_qs = Orders.objects.filter(user=user).order_by('-id')
        if not orders_qs.exists():
            return JsonResponse({'status': 'error', 'message': 'No orders found'})

        order_list = []
        total_amount = 0.0
        total_quantity = 0

        for order in orders_qs:
            cart_item = order.cart  # get the linked cart
            quantity = cart_item.quantity
            price = float(order.product.price)
            subtotal = price * quantity

            total_amount += subtotal
            total_quantity += quantity

            order_list.append({
                'order_id': order.id,
                'product_id': order.product.id,
                'product_name': order.product.product_name,
                'price': price,
                'quantity': quantity,
                'subtotal': subtotal,
                'status': order.status,
                'address': order.address,
                'date': order.date,
                'image': order.product.image.url if order.product.image else '',
            })

        return JsonResponse({
            'status': 'ok',
            'data': order_list,
            'total_amount': total_amount,
            'total_quantity': total_quantity
        })

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})





@csrf_exempt
def user_send_complaint(request):
    if request.method == 'POST':
        user_id = request.POST['lid']
        user = User.objects.get(id=user_id)
        complaint_text = request.POST['complaint']
        complaint = Complaint.objects.create(
            user=user,
            complaint_text=complaint_text,
            date=date.today(),
        )
        complaint.save()
        return JsonResponse({'status': 'ok', 'message': 'Complaint sent successfully'})
    else:
        return JsonResponse({'status': 'error', 'message': 'Only POST method allowed'})


@csrf_exempt
def user_view_complaints(request):
    if request.method == 'POST':
        lid = request.POST['lid']
        user = User.objects.get(id=lid)
        complaints = Complaint.objects.filter(user=user)

        data = []
        for c in complaints:
            data.append({
                'id': c.id,
                'complaint': c.complaint_text,
                'date': c.date,
                'reply': c.reply or '',
            })

        return JsonResponse({'status': 'ok', 'data': data})
    else:
        return JsonResponse({'status': 'error', 'message': 'Only POST method allowed'})


from django.views.decorators.csrf import csrf_exempt
from django.http import JsonResponse
from datetime import datetime


@csrf_exempt
def user_rate_product(request):
    if request.method == 'POST':
        user_id = request.POST.get('user_id')
        product_id = request.POST.get('product_id')
        rating_value = request.POST.get('rating')
        review_text = request.POST.get('review', '')

        if not user_id or not product_id or not rating_value:
            return JsonResponse({'status': 'error', 'message': 'Missing data'})

        user_id = int(user_id)
        product_id = int(product_id)
        rating_value = float(rating_value)

        user = User.objects.filter(id=user_id).first()
        product = Product.objects.filter(id=product_id).first()
        if not user or not product:
            return JsonResponse({'status': 'error', 'message': 'User or Product not found'})

        has_order = Orders.objects.filter(user=user, product=product, status='paid').exists()
        if not has_order:
            return JsonResponse({'status': 'error', 'message': 'You can only rate products you have purchased'})

        existing_rating = Rating.objects.filter(USER=user, product=product).first()

        if existing_rating:
            existing_rating.rating = str(rating_value)
            existing_rating.review = review_text
            existing_rating.date = datetime.now().strftime('%Y-%m-%d')
            existing_rating.save()
            return JsonResponse({'status': 'ok', 'message': 'Rating updated successfully'})
        else:
            Rating.objects.create(
                USER=user,
                product=product,
                rating=str(rating_value),
                review=review_text,
                date=datetime.now().strftime('%Y-%m-%d')
            )
            return JsonResponse({'status': 'ok', 'message': 'Rating submitted successfully'})

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})



@csrf_exempt
def view_product_ratings(request):
    if request.method == 'POST':
        product_id = request.POST.get('product_id')

        product = Product.objects.filter(id=product_id).first()
        ratings = Rating.objects.filter(product=product)

        rating_list = []
        for r in ratings:
            rating_list.append({
                'user_name': r.USER.username,
                'rating': r.rating,
                'review': r.review,
                'date': r.date,
            })

        avg_rating = ratings.aggregate(avg=Avg('rating'))['avg'] or 0.0  # <- handle None

        return JsonResponse({
            'status': 'ok',
            'average_rating': round(float(avg_rating), 1),
            'ratings': rating_list
        })

    return JsonResponse({'status': 'error', 'message': 'Invalid request method'})



@csrf_exempt
def user_send_feedback(request):
    if request.method == 'POST':
        lid = request.POST['lid']
        feedback_text = request.POST['feedback']

        user = User.objects.get(id=lid)

        Feedback.objects.create(
            USER=user,
            feedback=feedback_text,
            date=date.today()
        )

        return JsonResponse({'status': 'ok', 'message': 'Feedback submitted successfully'})
    else:
        return JsonResponse({'status': 'error', 'message': 'Only POST method allowed'})


@csrf_exempt
def user_view_feedback(request):
    if request.method == 'POST':
        lid = request.POST['lid']
        user = User.objects.get(id=lid)

        feedbacks = Feedback.objects.filter(USER=user)

        data = []
        for f in feedbacks:
            data.append({
                'id': f.id,
                'feedback': f.feedback,
                'submitted_date': f.date,
            })

        return JsonResponse({'status': 'ok', 'data': data})
    else:
        return JsonResponse({'status': 'error', 'message': 'Only POST method allowed'})
