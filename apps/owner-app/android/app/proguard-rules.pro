# Keep Razorpay Android Checkout classes during R8 release shrinking
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}
-keepclasseswithmembers class * {
  public void onPayment*(...);
}
