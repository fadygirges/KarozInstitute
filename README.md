# 📖 معهد الكاروز - Karoz Institute

مشروع متكامل لإدارة الدراسات الكتابية يشمل Backend بـ ASP.NET Core وتطبيق Flutter.

---

## 🗂️ هيكل المشروع

```
KarozInstitute/
├── Backend/
│   └── KarozInstitute.API/         ← ASP.NET Core 8 Web API
│       ├── Controllers/             ← API Controllers
│       ├── Models/                  ← Database Models (Entities)
│       ├── DTOs/                    ← Data Transfer Objects
│       ├── Data/                    ← DbContext & Migrations
│       ├── Repositories/            ← Repository Pattern
│       ├── Services/                ← Business Logic Layer
│       ├── Helpers/                 ← JWT, AutoMapper, etc.
│       └── Mappings/                ← AutoMapper Profiles
└── Frontend/
    └── karoz_app/                   ← Flutter Application
```

---

## ⚙️ متطلبات التشغيل

### Backend
- .NET 8 SDK
- SQL Server 2019+
- Visual Studio 2022 أو VS Code مع C# Extension

### Frontend
- Flutter SDK 3.x
- Dart SDK
- Android Studio أو VS Code

---

## 🚀 طريقة تشغيل الـ Backend

1. **استنساخ المشروع وفتح المجلد:**
```bash
cd Backend/KarozInstitute.API
```

2. **تعديل Connection String في `appsettings.json`:**
```json
"ConnectionStrings": {
  "DefaultConnection": "Server=YOUR_SERVER;Database=KarozDB;Trusted_Connection=True;TrustServerCertificate=True"
}
```

3. **تطبيق Migrations وإنشاء قاعدة البيانات:**
```bash
dotnet ef database update
```

4. **تشغيل الـ API:**
```bash
dotnet run
```

5. **فتح Swagger UI:**
```
https://localhost:5001/swagger
```

---

## 📱 طريقة تشغيل Flutter

1. **الدخول لمجلد Flutter:**
```bash
cd Frontend/karoz_app
```

2. **تثبيت الحزم:**
```bash
flutter pub get
```

3. **تعديل Base URL في `lib/core/constants/api_constants.dart`:**
```dart
static const String baseUrl = 'https://localhost:5001/api';
```

4. **تشغيل التطبيق:**
```bash
flutter run
```

---

## 🗄️ قاعدة البيانات

يمكن إنشاء قاعدة البيانات بطريقتين:

### الطريقة الأولى: EF Core Migrations (موصى بها)
```bash
dotnet ef migrations add InitialCreate
dotnet ef database update
```

### الطريقة الثانية: SQL Script
شغّل ملف `database_script.sql` مباشرة على SQL Server.

---

## 🔐 بيانات الدخول

لا توجد بيانات دخول افتراضية منشورة في هذا المستودع. أنشئ حسابًا آمنًا من خلال آلية التهيئة الخاصة بالتطبيق.

## 📦 NuGet Packages المستخدمة

| Package | الوظيفة |
|---------|---------|
| Microsoft.AspNetCore.Authentication.JwtBearer | JWT Authentication |
| Microsoft.AspNetCore.Identity.EntityFrameworkCore | ASP.NET Identity |
| Microsoft.EntityFrameworkCore.SqlServer | SQL Server ORM |
| Microsoft.EntityFrameworkCore.Tools | EF Core Tools |
| AutoMapper.Extensions.Microsoft.DependencyInjection | Object Mapping |
| Swashbuckle.AspNetCore | Swagger Documentation |
| BCrypt.Net-Next | Password Hashing |

---

## 📱 Flutter Packages المستخدمة

| Package | الوظيفة |
|---------|---------|
| dio | HTTP Client |
| provider | State Management |
| flutter_secure_storage | JWT Token Storage |
| shared_preferences | Local Storage |
| google_fonts | Custom Fonts |
| fl_chart | Charts & Statistics |
| shimmer | Loading Effects |
| cached_network_image | Image Caching |
| intl | Date Formatting |
| fluttertoast | Toast Messages |

## تشغيل Docker

من مجلد `Backend`:
```bash
cp .env.example .env
# عدّل القيم داخل .env
docker compose --env-file .env up -d --build
```
