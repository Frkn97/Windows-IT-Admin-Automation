# Windows Server & Active Directory PowerShell Otomasyon Paketi

Kurumsal IT Sistem Yönetimi ve Helpdesk operasyonlarında tekrarlayan görevleri standartlaştırmak, insan hatasını en aza indirmek ve proaktif sistem izleme sağlamak amacıyla geliştirilmiş PowerShell otomasyon betikleri.

---

## 🛠️ Betik Mimarisi ve Yetenekler

| Dosya Adı | Görev ve İşlev | Hedef Ortam |
| :--- | :--- | :--- |
| **Bulk-ADUserCreate.ps1** | İK tarafından sağlanan `new_hires.csv` dosyasını okuyarak kullanıcıları departman OU'larına (`IT`, `Finance`) otomatik oluşturur, ilk oturumda parola değişimini zorunlu kılar ve RBAC güvenlik gruplarına (`GRP-Finance`) atar. | Active Directory (`husmek.local`) |
| **System-HealthCheck.ps1** | CPU, RAM, disk doluluk oranlarını (%85 kritik eşik uyarısıyla) ve temel Windows servislerini (`NTDS`, `DNS`, `DHCPServer`, `Netlogon`, `Spooler`) denetleyerek yönetici özetini **HTML Raporu** olarak dışa aktarır. | Windows Server 2022 |
| **new_hires.csv** | Toplu kullanıcı oluşturma betiği için örnek İK personel giriş veri seti. | Veri Kaynağı |

---

## 📸 Uygulama Kanıtları ve Çıktılar

### 1. Toplu Active Directory Kullanıcı Oluşturma ve RBAC Ataması
![Bulk AD User Creation](screenshots/01-bulk-user-creation.png)

### 2. Otomatik HTML Sistem Sağlığı Denetim Raporu
![System Health HTML Report](screenshots/02-system-health-report.png)

---

## 🚀 Kullanım

    Set-ExecutionPolicy Bypass -Scope Process -Force
    .\Bulk-ADUserCreate.ps1 -CsvPath "C:\IT-Automation\new_hires.csv"
    .\System-HealthCheck.ps1 -ReportPath "C:\IT-Automation\SystemHealthReport.html"

---

## ⏰ Zamanlanmış Görev (Task Scheduler) Entegrasyonu
Sistem sağlığı denetiminin her sabah `08:00`'de otomatik çalışması için Windows Task Scheduler kaydı:

    $Action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\IT-Automation\System-HealthCheck.ps1"
    $Trigger = New-ScheduledTaskTrigger -Daily -At 8:00AM
    Register-ScheduledTask -TaskName "Daily-System-HealthCheck" -Action $Action -Trigger $Trigger -RunLevel Highest
