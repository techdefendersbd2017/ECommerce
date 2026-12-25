# Phase 1 (ধাপ ২): Login ও Role — কাজের নোট

## কীভাবে কাজ করছি
একবারে একটি module। প্রতিটিতে ক্রম: Stored Procedure → DataAccess → BusinessLogic → পাতা।

**স্তর:** পাতা (`Account/`) → `AuthService` (যাচাই ও নিয়ম) → `UserRepository` → `SqlHelper` → Stored Procedure।

## কোন ফাইলের কী কাজ
| ফাইল | কাজ |
|---|---|
| Database/Procedures/01_Auth.sql | ৫টি procedure: login তথ্য, login ফলাফল, role, customer ও Super Admin তৈরি |
| Web.config | Connection string, login নিয়ম, Admin/Seller ফোল্ডার সুরক্ষা |
| Global.asax(.cs) | প্রতি request-এ database থেকে role বসানো |
| DataAccess/ | Procedure ডাকা |
| BusinessLogic/AuthService.cs | Input যাচাই, login, registration |
| Helpers/PasswordHelper.cs | PBKDF2 দিয়ে password hash |
| Helpers/BasePage.cs | CSRF সুরক্ষা |
| Site.Master | সাধারণ layout ও Logout |
| Account/ | Login, Register, Setup |

## Login কীভাবে হয়
1. Email দিয়ে hash ও salt আনা হয়।
2. দেওয়া password একই salt দিয়ে hash করে মিলানো হয়।
3. ৫ বার ভুল হলে ১৫ মিনিট lock।
4. সফল হলে cookie-তে শুধু UserID থাকে।

## Validation নিয়ম
নাম ২–১০০ অক্ষর; সঠিক email; বাংলাদেশি মোবাইল (01XXXXXXXXX); password ৮–১০০ অক্ষর।

## চালু করবেন যেভাবে
1. `01_Auth.sql` চালান (আগের ৩টি script-এর পরে)।
2. Visual Studio-তে **ASP.NET Web Application (.NET Framework 4.7.2)** → Empty → Web Forms, নাম `ECommerce`।
3. ফাইলগুলো একই ফোল্ডার কাঠামোয় রেখে **Include In Project** করুন।
4. `Web.config`-এ server নাম ঠিক করুন এবং `SetupKey`-তে গোপন কথা দিন।
5. Build করে `/Account/Setup.aspx` খুলে Super Admin বানান, তারপর `SetupKey` আবার ফাঁকা করুন।

## পরীক্ষা
| কাজ | প্রত্যাশিত ফল |
|---|---|
| Customer register ও login | Home-এ "Customer" |
| একই email আবার | "already registered" |
| ৫ বার ভুল password, তারপর সঠিকটি | login হবে না (১৫ মিনিট) |
| Setup দিয়ে দ্বিতীয় Super Admin | "already exists" |
| Logout | Login/Register link ফিরবে |

## Phase 1-এ বাকি
Seller registration, User management, Role ও Permission পাতা, AuditLog।

## অবস্থা
এই code এখনো build বা run করে পরীক্ষা করা হয়নি। Live server-এ HTTPS, `requireSSL="true"` ও `debug="false"` দিন।
