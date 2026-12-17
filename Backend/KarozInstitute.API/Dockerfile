# ============================================================
# Dockerfile - KarozInstitute.API (.NET 8)
# Multi-stage build: مرحلة بناء + مرحلة تشغيل خفيفة
# ============================================================

# ---- مرحلة البناء ----
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# انسخ csproj الأول عشان نستفيد من الـ Docker layer caching
COPY ["KarozInstitute.API.csproj", "./"]
RUN dotnet restore "KarozInstitute.API.csproj"

# انسخ باقي الكود وابني
COPY . .
RUN dotnet publish "KarozInstitute.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

# ---- مرحلة التشغيل (Runtime فقط، بدون SDK) ----
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

# مستخدم غير root لأمان أفضل
RUN adduser --disabled-password --gecos "" appuser
USER appuser

EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production

COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "KarozInstitute.API.dll"]
