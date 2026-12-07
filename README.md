# آزمایش ۳ — یوآرت (مرحله شبیه‌سازی در مدل‌سیم)

## ساختار پوشه‌ها
```
src/  -> ماژول‌های طراحی
tb/   -> تست‌بنچ‌ها
do/   -> اسکریپت‌های اجرای مدل‌سیم
```

## روش اول: اضافه کردن به پروژه مدل‌سیم
۱. یک پروژه جدید بسازید.
۲. همه فایل‌های پوشه‌های زیر را با «افزودن فایل موجود» اضافه کنید:
```
src/*.v   tb/*.v
```
۳. همه را کامپایل کنید.
۴. از زبانه کتابخانه، داخل کتابخانه ورک، روی هر تست‌بنچ دوبار کلیک کنید، سیگنال‌ها را به پنجره موج بیاورید و اجرا کنید:
```
run -all
```

## روش دوم: اسکریپت آماده (پیشنهادی)
در پنجره ترنسکریپت:
```
cd C:/path/to/UART_Lab3/do
do run_Transmitter.do
```
اسکریپت‌های دیگر:
```
do run_OnePulser.do
do run_Freq_Divider.do
do run_Receiver.do
do run_UART.do
do run_all.do
```

## نتیجه مورد انتظار
در ترنسکریپت هر تست باید این بیاید:
```
errors = 0
```
مقدارهای سیگنال گات در تست‌بنچ فرستنده به ترتیب:
```
34a 202 300 200 3fe 278 224 38c   (end at 2700 ns)
```

## نگاشت ماژول‌ها به شکل روی تخته
```
UART.v              top: push_button(KEY0), SW[7:0], rst (switch SW9), CLOCK_50, LEDR[7:0]
Freq_Divider.v      Frq_Divider  (%12)  -> clk_Slow
OnePulser.v         IDLE -> High -> Low  (valid = 1 in High)
Transmitter.v       "Transceiver": TX_Controller + CounterData + ShiftRegister + MUX(1'b1 / bit)
Receiver.v          RX_Controller + CounterHalf + CounterFull + CounterData + ShiftRegister
Counter.v           generic counter: cnt / init(ldC) / co
```
