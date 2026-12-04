# Script doi ten file .dart sang tieng Viet va sua import.
# Cach chay: mo PowerShell, di chuyen vao thu muc goc du an (E:\HocFlutter\app_japan) roi chay:
#   powershell -ExecutionPolicy Bypass -File .\doi_ten_file.ps1

$goc = (Get-Location).Path
$thuMucLib = Join-Path $goc 'lib'

if (-not (Test-Path $thuMucLib)) {
    Write-Host 'Khong thay thu muc lib. Hay chay script o thu muc goc du an.'
    exit
}

# 1. Sao luu ra ngoai du an (de khong bi flutter analyze quet nham)
$saoLuu = Join-Path (Split-Path $goc -Parent) ((Split-Path $goc -Leaf) + '_sao_luu_lib')
if (-not (Test-Path $saoLuu)) {
    Copy-Item $thuMucLib $saoLuu -Recurse
    Write-Host "Da sao luu lib vao: $saoLuu"
}

# 2. Bang doi ten (ten cu khong co .dart -> ten moi khong co .dart)
$bang = [ordered]@{
    # ----- screens -----
    'Language_screen'          = 'man_ngon_ngu'
    'survey_screen'            = 'man_khao_sat'
    'welcome_screen'           = 'man_chao_mung'
    'intro_feature_screen'     = 'man_gioi_thieu'
    'topic_screen'             = 'man_chu_de'
    'reminder_screen'          = 'man_nhac_nho'
    'duration_screen'          = 'man_thoi_gian_hoc'
    'motivation_screen'        = 'man_dong_vien'
    'streak_intro_screen'      = 'man_gioi_thieu_chuoi_ngay'
    'potion_screen'            = 'man_binh_nuoc'
    'goal_screen'              = 'man_muc_tieu'
    'streak_screen'            = 'man_lich_chuoi_ngay'
    'login_screen'             = 'man_dang_nhap'
    'auth_screen'              = 'man_xac_thuc'
    'lesson_list_screen'       = 'man_danh_sach_bai_hoc'
    'lesson_detail_screen'     = 'man_chi_tiet_bai_hoc'
    'lesson_screen'            = 'man_luyen_tap'
    'quiz_screen'              = 'man_lam_bai_thi'
    'flashcard_screen'         = 'man_the_ghi_nho'
    'video_detail_screen'      = 'man_chi_tiet_video'
    'greeting_video_screen'    = 'man_video_chao_hoi'
    # cac file duoi day minh chua xem noi dung, ten moi la du doan theo ten file
    'morning_video_screen'     = 'man_video_chao_buoi_sang'
    'breakfast_video_screen'   = 'man_video_bua_sang'
    'counting_video_screen'    = 'man_video_dem_so'
    'intro_video_screen'       = 'man_video_tu_gioi_thieu'
    'hoi_duong_screen'         = 'man_video_hoi_duong'
    'mua_do'                   = 'man_video_mua_do'
    # ----- tabs -----
    'vocabulary_tab'           = 'tab_tu_vung'
    'quiz_tab'                 = 'tab_luyen_thi'
    'video_tab'                = 'tab_video'
    'account_tab'              = 'tab_tai_khoan'
    # ----- services -----
    'auth_service'             = 'dich_vu_tai_khoan'
    # ----- widgets -----
    'cloud_mascot'             = 'linh_vat_kumoji'
}

# 3. Sua cac dong import trong tat ca file .dart (lib va test)
$thuMucCanSua = @($thuMucLib)
$thuMucTest = Join-Path $goc 'test'
if (Test-Path $thuMucTest) { $thuMucCanSua += $thuMucTest }

$utf8KhongBom = New-Object System.Text.UTF8Encoding($false)
$soFileDaSua = 0

foreach ($thuMuc in $thuMucCanSua) {
    foreach ($f in (Get-ChildItem $thuMuc -Recurse -Filter *.dart)) {
        $cu = [System.IO.File]::ReadAllText($f.FullName)
        $moi = $cu
        foreach ($tenCu in $bang.Keys) {
            $mau = '(?<![A-Za-z0-9_])' + [regex]::Escape($tenCu) + '(?=\.dart)'
            $moi = [regex]::Replace($moi, $mau, $bang[$tenCu])
        }
        if ($moi -ne $cu) {
            [System.IO.File]::WriteAllText($f.FullName, $moi, $utf8KhongBom)
            $soFileDaSua++
        }
    }
}
Write-Host "Da sua import trong $soFileDaSua file."

# 4. Doi ten file that
$soFileDaDoi = 0
foreach ($tenCu in $bang.Keys) {
    $tim = Get-ChildItem $thuMucLib -Recurse -Filter ($tenCu + '.dart') -ErrorAction SilentlyContinue
    foreach ($f in $tim) {
        Rename-Item $f.FullName -NewName ($bang[$tenCu] + '.dart')
        Write-Host ("  {0}.dart  ->  {1}.dart" -f $tenCu, $bang[$tenCu])
        $soFileDaDoi++
    }
}
Write-Host "Da doi ten $soFileDaDoi file."
Write-Host 'Xong. Hay chay: flutter pub get   roi   flutter analyze'
