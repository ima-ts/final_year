from django.urls import path

from myapp import views

urlpatterns = [
    path('', views.home, name='home'),
    path('login', views.login, name='login'),
    path('logout_view', views.logout_view, name='logout_view'),

    path('admin_home', views.admin_home, name='admin_home'),
    path('admin_view_users', views.admin_view_users, name='admin_view_users'),
    path('admin_view_eye_specialist', views.admin_view_eye_specialist, name='admin_view_eye_specialist'),
    path('admin_approve_eye_specialist/<int:id>', views.admin_approve_eye_specialist,
         name='admin_approve_eye_specialist'),
    path('admin_reject_eye_specialist/<int:id>', views.admin_reject_eye_specialist, name='admin_reject_eye_specialist'),

    path('admin_view_complaints', views.admin_view_complaints, name='admin_view_complaints'),
    path('admin_reply_complaints/<int:id>', views.admin_reply_complaints, name='admin_reply_complaints'),
    path('admin_send_notification', views.admin_send_notification, name='admin_send_notification'),
    path('admin_view_feedbacks', views.admin_view_feedbacks, name='admin_view_feedbacks'),
    path('admin_add_category', views.admin_add_category, name='admin_add_category'),
    path('admin_edit_category/<int:id>', views.admin_edit_category, name='admin_edit_category'),
    path('admin_delete_category/<int:id>', views.admin_delete_category, name='admin_delete_category'),

    path('admin_view_store', views.admin_view_store, name='admin_view_store'),
    path('admin_approve_store/<int:id>', views.admin_approve_store, name='admin_approve_store'),
    path('admin_reject_store/<int:id>', views.admin_reject_store, name='admin_reject_store'),
    path('admin_view_store_products/<int:store_id>', views.admin_view_store_products, name='admin_view_store_products'),
    path('admin_view_product_orders/<int:product_id>', views.admin_view_product_orders, name='admin_view_product_orders'),

    # ======================= Eye Specialist ========================================================
    path('eye_specialist_register', views.eye_specialist_register, name='eye_specialist_register'),
    path('eye_specialist_home', views.eye_specialist_home, name='eye_specialist_home'),
    path('eye_specialist_profile', views.eye_specialist_profile, name='eye_specialist_profile'),
    path('eye_specialist_edit_profile', views.eye_specialist_edit_profile, name='eye_specialist_edit_profile'),
    path('eye_specialist_add_consultating_time', views.eye_specialist_add_consultating_time,
         name='eye_specialist_add_consultating_time'),
    path('eye_specialist_delete_consultation_time/<int:id>', views.eye_specialist_delete_consultation_time,
         name='eye_specialist_delete_consultation_time'),
    path('eye_specialist_send_complaints', views.eye_specialist_send_complaints, name='eye_specialist_send_complaints'),
    path('eye_specialist_view_booking', views.eye_specialist_view_booking, name='eye_specialist_view_booking'),
    path('eye_specialist_approve_booking/<int:booking_id>', views.eye_specialist_approve_booking,
         name='eye_specialist_approve_booking'),
    path('eye_specialist_reject_booking/<int:booking_id>', views.eye_specialist_reject_booking,
         name='eye_specialist_reject_booking'),
    path('eye_specialist_view_paid_bookings', views.eye_specialist_view_paid_bookings,
         name='eye_specialist_view_paid_bookings'),

    path('eye_specialist_chat/<int:id>/', views.eye_specialist_chat, name='eye_specialist_chat'),
    path('eye_specialist_view_chat/', views.eye_specialist_view_chat, name='eye_specialist_view_chat'),
    path('eye_specialist_send_chat/', views.eye_specialist_send_chat, name='eye_specialist_send_chat'),

    path('eye_specialist_check_eye/', views.eye_specialist_check_eye, name='eye_specialist_check_eye'),

    path('eye_specialist_diagnosis/<int:user_id>', views.eye_specialist_diagnosis, name='eye_specialist_diagnosis'),
    path('eye_specialist_update_diagnosis/<int:diagnosis_id>', views.eye_specialist_update_diagnosis,name='eye_specialist_update_diagnosis'),
    path('eye_specialist_delete_diagnosis/<int:id>', views.eye_specialist_delete_diagnosis,name='eye_specialist_delete_diagnosis'),
    path('eye_specialist_prescription/<int:booking_id>', views.eye_specialist_prescription,name='eye_specialist_prescription'),
    path('eye_specialist_update_prescription/<int:pres_id>', views.eye_specialist_update_prescription,name='eye_specialist_update_prescription'),
    path('eye_specialist_delete_prescription/<int:id>', views.eye_specialist_delete_prescription,name='eye_specialist_delete_prescription'),
    path('eye_specialist_diet_plan/<int:booking_id>', views.eye_specialist_diet_plan, name='eye_specialist_diet_plan'),
    path('eye_specialist_update_diet_plan/<int:diet_id>', views.eye_specialist_update_diet_plan,name='eye_specialist_update_diet_plan'),
    path('eye_specialist_delete_diet_plan/<int:id>', views.eye_specialist_delete_diet_plan,name='eye_specialist_delete_diet_plan'),
    path('eye_specialist_view_notifications', views.eye_specialist_view_notifications,name='eye_specialist_view_notifications'),

    # ======================== Store ======================================================================
    path('store_register', views.store_register, name='store_register'),
    path('store_home', views.store_home, name='store_home'),
    path('store_profile', views.store_profile, name='store_profile'),
    path('store_edit_profile', views.store_edit_profile, name='store_edit_profile'),
    path('store_add_product', views.store_add_product, name='store_add_product'),
    path('store_view_product', views.store_view_product, name='store_view_product'),
    path('store_edit_product/<int:id>', views.store_edit_product, name='store_edit_product'),
    path('store_delete_product/<int:id>', views.store_delete_product, name='store_delete_product'),
    path('store_send_complaints', views.store_send_complaints, name='store_send_complaints'),
    path('store_view_all_orders', views.store_view_all_orders, name='store_view_all_orders'),

    # ========================= USER ==========================================================================

    path('user_register/', views.user_register, name='user_register'),
    path('user_login/', views.user_login, name='user_login'),
    path('logout_user/', views.logout_user, name='logout_user'),
    path('viewprofile/', views.viewprofile, name='viewprofile'),
    path('editprofile/', views.editprofile, name='editprofile'),
    path('user_view_eye_specialist/', views.user_view_eye_specialist, name='user_view_eye_specialist'),
    path('update_location/', views.update_location, name='update_location'),
    path('user_view_consultation_schedule/', views.user_view_consultation_schedule,
         name='user_view_consultation_schedule'),
    path('user_book_appointment/', views.user_book_appointment, name='user_book_appointment'),
    path('user_view_booking_details/', views.user_view_booking_details, name='user_view_booking_details'),
    path('user_booking_payment/', views.user_booking_payment, name='user_booking_payment'),

    path('user_send_chat/', views.user_send_chat, name='user_send_chat'),
    path('user_view_chat/', views.user_view_chat, name='user_view_chat'),


    path('user_view_prescriptions/', views.user_view_prescriptions, name='user_view_prescriptions'),
    path('user_view_diet_plans/', views.user_view_diet_plans, name='user_view_diet_plans'),
    path('user_view_diagnosis/', views.user_view_diagnosis, name='user_view_diagnosis'),

    path('chatbot/', views.chatbot, name='chatbot'),

    path('user_view_store/', views.user_view_store, name='user_view_store'),
    path('user_view_products/', views.user_view_products, name='user_view_products'),

    path('user_add_to_cart/', views.user_add_to_cart, name='user_add_to_cart'),
    path('user_view_cart/', views.user_view_cart, name='user_view_cart'),
    path('user_remove_from_cart/', views.user_remove_from_cart, name='user_remove_from_cart'),
    path('user_checkout_details/', views.user_checkout_details, name='user_checkout_details'),
    path('user_buy_product/', views.user_buy_product, name='user_buy_product'),
    path('user_buy_all_products/', views.user_buy_all_products, name='user_buy_all_products'),
    path('user_view_orders/', views.user_view_orders, name='user_view_orders'),
    path('user_rate_product/', views.user_rate_product, name='user_rate_product'),
    path('view_product_ratings/', views.view_product_ratings, name='view_product_ratings'),

    path('user_send_complaint/', views.user_send_complaint, name='user_send_complaint'),
    path('user_view_complaints/', views.user_view_complaints, name='user_view_complaints'),
    path('user_send_feedback/', views.user_send_feedback, name='user_send_feedback'),
    path('user_view_feedback/', views.user_view_feedback, name='user_view_feedback'),


]
