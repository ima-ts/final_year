from django.contrib.auth.models import User
from django.db import models

# Create your models here.

class Eye_Specialist(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('approved', 'Approved'),
        ('rejected', 'Rejected')
    ]

    USER=models.OneToOneField(User,on_delete=models.CASCADE)
    name=models.CharField(max_length=250)
    qualification=models.CharField(max_length=250)
    phone=models.CharField(max_length=250)
    email=models.CharField(max_length=250)
    place=models.CharField(max_length=250)
    proof=models.FileField(upload_to='eye_specialist_proof')
    consultation_fees = models.CharField(max_length=200, blank=True, null=True)
    latitude=models.CharField(max_length=200)
    longitude=models.CharField(max_length=200)
    approval_status=models.CharField(max_length=250,choices=STATUS_CHOICES,default='pending')




class ConsultationSchedule(models.Model):
    WEEK_DAYS = [
        ('Monday', 'Monday'),
        ('Tuesday', 'Tuesday'),
        ('Wednesday', 'Wednesday'),
        ('Thursday', 'Thursday'),
        ('Friday', 'Friday'),
        ('Saturday', 'Saturday'),
        ('Sunday', 'Sunday'),
    ]

    eye_specialist = models.ForeignKey(Eye_Specialist, on_delete=models.CASCADE)
    day = models.CharField(max_length=10, choices=WEEK_DAYS)
    start_time = models.CharField(max_length=200)
    end_time = models.CharField(max_length=200)





class Booking(models.Model):
    BOOKING_STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('booking_confirmed', 'Booking Confirmed'),
        ('rejected', 'Rejected'),
    ]

    PAYMENT_STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('paid', 'Paid'),
        ('failed', 'Failed'),
    ]

    user = models.ForeignKey(User, on_delete=models.CASCADE)
    consultation_schedule = models.ForeignKey(ConsultationSchedule, on_delete=models.CASCADE)
    description = models.CharField(max_length=250)
    booking_status = models.CharField(max_length=50, choices=BOOKING_STATUS_CHOICES, default='pending')
    payment_status = models.CharField(max_length=50, choices=PAYMENT_STATUS_CHOICES, default='pending')
    created_at = models.CharField(max_length=200)




class Complaint(models.Model):
    user=models.ForeignKey(User,on_delete=models.CASCADE)
    complaint_text =models.CharField(max_length=200)
    reply=models.CharField(max_length=200,null=True,blank=True)
    date=models.CharField(max_length=200)

class Notification(models.Model):
    eye_specialist = models.ForeignKey(Eye_Specialist, on_delete=models.CASCADE)
    notification_text=models.CharField(max_length=200)
    date=models.CharField(max_length=200)

class Category(models.Model):
    category_name = models.CharField(max_length=100, unique=True)


class Store(models.Model):
    STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('approved', 'Approved'),
        ('rejected', 'Rejected')
    ]
    USER = models.OneToOneField(User, on_delete=models.CASCADE)
    store_name=models.CharField(max_length=200)
    phone = models.CharField(max_length=250)
    email = models.CharField(max_length=250)
    place = models.CharField(max_length=250)
    latitude=models.CharField(max_length=250)
    longitude=models.CharField(max_length=250)
    proof = models.FileField(upload_to='store_proof')
    approval_status = models.CharField(max_length=250, choices=STATUS_CHOICES, default='pending')


class Product(models.Model):
    category=models.ForeignKey(Category,on_delete=models.CASCADE)
    store=models.ForeignKey(Store,on_delete=models.CASCADE)
    product_name=models.CharField(max_length=200)
    description=models.CharField(max_length=200)
    image = models.ImageField(upload_to='product')
    price = models.CharField(max_length=200)
    stock = models.CharField(max_length=200)
    date = models.CharField(max_length=200)


class UserProfile(models.Model):
    USER=models.OneToOneField(User,on_delete=models.CASCADE)
    profile_photo = models.CharField(max_length=250,default='')
    first_name=models.CharField(max_length=250)
    last_name=models.CharField(max_length=250)
    email=models.CharField(max_length=250)
    phone=models.CharField(max_length=250)
    place=models.CharField(max_length=250)
    gender=models.CharField(max_length=250)
    age=models.CharField(max_length=250)
    date_registered=models.CharField(max_length=250)




class BookingPayment(models.Model):
    PAYMENT_CHOICES = [
        ('pending', 'Pending'),
        ('completed', 'Completed'),
        ('failed', 'Failed'),
    ]

    booking = models.ForeignKey('Booking', on_delete=models.CASCADE, null=True, blank=True)
    amount = models.CharField(max_length=250)
    date = models.CharField(max_length=250)

    booking_status = models.CharField(max_length=250,choices=PAYMENT_CHOICES,default='pending',)


class Chat_new(models.Model):
    FROM_ID=models.ForeignKey(User,on_delete=models.CASCADE,related_name='user1')
    TO_ID=models.ForeignKey(User,on_delete=models.CASCADE,related_name='user2')
    message =  models.CharField(max_length=100)
    date =  models.CharField(max_length=100)




class User_Diagnosis(models.Model):
    SEVERITY_CHOICES = [
        ('mild', 'Mild'),
        ('moderate', 'Moderate'),
        ('severe', 'Severe'),
    ]

    USER = models.ForeignKey(User, on_delete=models.CASCADE)
    eye_specialist = models.ForeignKey(Eye_Specialist, on_delete=models.CASCADE)
    disease = models.CharField(max_length=255)
    symptom_analysis = models.CharField(max_length=255,help_text="e.g., Blurred vision, eye pain, redness etc.")
    risk_factor = models.CharField(max_length=200,help_text="e.g., diabetes, family history, hypertension etc.")
    severity = models.CharField(max_length=10, choices=SEVERITY_CHOICES)
    description = models.CharField(max_length=200)
    treatment_suggestions = models.CharField(max_length=200,help_text="e.g., eye drops, glasses, medicine intake")
    last_updated_date = models.CharField(max_length=200)


class Prescription(models.Model):
    booking = models.ForeignKey(Booking, on_delete=models.CASCADE)
    analysis = models.CharField(max_length=200)
    medicine = models.CharField(max_length=200)
    description = models.CharField(max_length=200)
    date = models.CharField(max_length=200)



class Diet_Plan(models.Model):
    DIET_TYPE_CHOICES = [
        ('weight_gain', 'Weight Gain'),
        ('weight_loss', 'Weight Loss'),
        ('maintenance', 'Maintenance'),
        ('balanced', 'Balanced Diet'),
        ('eye_health', 'Eye Health'),
        ('dry_eye', 'Dry Eye Care'),
        ('diabetic_eye', 'Diabetic Eye Care'),
        ('post_surgery', 'Post Surgery Recovery'),
    ]

    booking = models.ForeignKey(Booking, on_delete=models.CASCADE)
    diet_type = models.CharField(max_length=50, choices=DIET_TYPE_CHOICES)
    diet_details = models.CharField(max_length=200)
    description = models.CharField(max_length=200)
    date = models.CharField(max_length=200)



class Cart(models.Model):
    options = (
        ("in-cart", "in-cart"),
        ("order-placed", "order-placed"),
        ("cancelled", "cancelled")
    )

    product=models.ForeignKey(Product,on_delete=models.CASCADE)
    USER=models.ForeignKey(User,on_delete=models.CASCADE)
    date = models.CharField(max_length=200)
    status = models.CharField(max_length=200, choices=options, default="in-cart")
    quantity = models.PositiveIntegerField(default=1)


class Orders(models.Model):
    product=models.ForeignKey(Product,on_delete=models.CASCADE)
    user=models.ForeignKey(User,on_delete=models.CASCADE)
    cart=models.ForeignKey(Cart,on_delete=models.CASCADE)
    date = models.CharField(max_length=200)
    options=(
        ('pending', 'Pending'),
        ('paid', 'Paid'),
    )
    status=models.CharField(max_length=200,choices=options,default="pending")
    address=models.CharField(max_length=260,null=True)


class Payment_Products(models.Model):
    order_master = models.ForeignKey(Orders, on_delete=models.CASCADE)
    amount = models.CharField(max_length=200)
    date = models.CharField(max_length=200)

class Feedback(models.Model):
    USER=models.ForeignKey(User,on_delete=models.CASCADE)
    feedback=models.CharField(max_length=200)
    date = models.CharField(max_length=200)

class Rating(models.Model):
    USER=models.ForeignKey(User,on_delete=models.CASCADE)
    product = models.ForeignKey(Product, on_delete=models.CASCADE)
    rating=models.CharField(max_length=200,null=True,blank=True)
    review=models.CharField(max_length=200,null=True,blank=True)
    date = models.CharField(max_length=200)
