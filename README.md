# NVDstore

> **Bản cá nhân hoá của [SideStore](https://github.com/SideStore/SideStore) (nhánh `develop`): đổi thương hiệu thành NVDstore, giao diện tiếng Việt hoàn toàn, chỉ 3 tab — Quản lý, App đã cài, Cài đặt — gia hạn qua 4G mặc định TẮT (bật lại ở tab Quản lý khi không có Wi-Fi) và tự động gia hạn hằng ngày.**
>
> A personalised fork of [SideStore](https://github.com/SideStore/SideStore) (`develop` branch): rebranded as NVDstore, fully Vietnamese interface, only 3 tabs — Manage, Installed Apps, Settings — cellular refresh OFF by default (turn it back on in the Manage tab when there is no Wi-Fi), and automatic daily refresh.

## Bản 1.2 / Version 1.2

- **Build 3 — cấu hình mặc định sạch:** gia hạn qua 4G mặc định TẮT cho máy cài mới (tránh tốn dữ liệu di động; bật lại ở tab Quản lý → "Cho phép gia hạn qua 4G" khi không có Wi-Fi); maintenance pass 11 chạy 1 lần khi nâng cấp, ép đúng 3 giá trị trên máy đã cài — tắt gia hạn 4G, bật lại LocalDevVPN, tắt EMProxy/WireGuard — sau đó người dùng tự bật lại 4G nếu cần; giữ nguyên các sửa chữa build 7/9 và build 1/2 (header `Mac OS X;`, máy chủ mac-ani mặc định, fallback `10.7.0.1`, EMProxy/WireGuard, đa tài khoản, failover Anisette, heartbeat minimuxer).
- **Build 3 — clean pre-set configuration:** cellular refresh OFF by default on fresh installs (avoids mobile data use; turn it back on in the Manage tab → "Allow refresh over 4G" when there is no Wi-Fi); maintenance pass 11 runs once on upgrade, forcing exactly 3 values on existing installs — cellular refresh off, LocalDevVPN back on, EMProxy/WireGuard off — after which the user can turn cellular back on if needed; build 7/9 and build 1/2 fixes kept (`Mac OS X;` header, mac-ani default server, `10.7.0.1` fallback, EMProxy/WireGuard, multi-account, Anisette failover, minimuxer heartbeat).

- **Build 2 — sửa heartbeat minimuxer + sửa Anisette:** submodule minimuxer chuyển sang fork `nvd29u1/minimuxer` (nhánh `nvd-heartbeat-fix`, commit `569fad08`) — heartbeat ngủ đúng khoảng sau mỗi nhịp (đơn vị mili giây, giữ `* 1_000_000`), dừng/khởi động lại sạch, ép làm mới khi cần — giúp phiên kết nối với máy ổn định hơn khi gia hạn; Anisette: đăng nhập trên máy lỗi thì tự chuyển sang máy chủ remote, sửa lỗi -80045, `normalizedClientInfo` chống chuỗi `macOS;`, đồng bộ User-Agent GrandSlam; giữ nguyên các sửa chữa build 7/9 (header `Mac OS X;`, máy chủ mac-ani mặc định, fallback `10.7.0.1`, EMProxy/WireGuard).
- **Build 2 — minimuxer heartbeat fix + Anisette fixes:** the minimuxer submodule now points to fork `nvd29u1/minimuxer` (branch `nvd-heartbeat-fix`, commit `569fad08`) — the heartbeat sleeps the correct interval after every beat (milliseconds, kept `* 1_000_000`), clean stop/restart, forced refresh when needed — keeping the device session stable during refresh; Anisette: on-device sign-in failure falls back to a remote server, -80045 repair, `normalizedClientInfo` hardened against `macOS;`, GrandSlam User-Agent sync; build 7/9 fixes kept (`Mac OS X;` header, mac-ani default server, `10.7.0.1` fallback, EMProxy/WireGuard).
- **Build 1 — đa tài khoản Apple ID + Anisette tự đổi máy chủ + chỉ bật VPN khi gia hạn:** mỗi app nhớ tài khoản đã ký nó (màn Tài khoản ở Cài đặt → Tài khoản, thêm/xoá/đặt mặc định/đổi tài khoản ký từng app), các tài khoản gia hạn độc lập theo nhóm — một tài khoản gặp sự cố (hết phiên, bị thu hồi chứng chỉ, đủ 3 app) không ảnh hưởng tài khoản khác; Anisette chết thì tự thử máy chủ tiếp theo rồi mới báo lỗi, lỗi đăng nhập -80046/-80045/-22411 dịch ra tiếng Việt dễ hiểu kèm cách sửa, đăng nhập thử lại tối đa 3 lần khi lỗi tạm thời phía máy chủ; công tắc "Chỉ bật VPN khi gia hạn" ở tab Quản lý (mặc định TẮT) — VPN chỉ bật lên để gia hạn rồi tắt ngay sau đó, chỉ áp dụng chế độ LocalDevVPN; maintenance pass 10 gỡ 4 máy chủ Anisette đã ngừng hoạt động; giữ nguyên các sửa chữa build 7/9 (header `Mac OS X;`, máy chủ mac-ani mặc định, fallback `10.7.0.1`, EMProxy/WireGuard).
- **Build 1 — multi-account Apple ID + Anisette failover + VPN only during refresh:** each app remembers the account that signed it (Accounts screen in Settings → Accounts: add/remove/set default/change an app's signing account), accounts refresh independently in groups — one account failing (expired session, revoked certificate, 3-app limit) does not affect the others; a dead Anisette server is automatically replaced by the next one before an error is shown, sign-in errors -80046/-80045/-22411 are translated to plain Vietnamese with fixes, and sign-in retries up to 3 times on transient server errors; the "Only enable VPN during refresh" toggle in the Manage tab (default OFF) — the VPN turns on for the refresh and off again right after, LocalDevVPN mode only; maintenance pass 10 removes 4 retired Anisette servers; build 7/9 fixes kept (`Mac OS X;` header, mac-ani default server, `10.7.0.1` fallback, EMProxy/WireGuard).

## Bản 1.1 / Version 1.1

- Chỉ còn 3 tab: **Quản lý** (công tắc Tự bật LocalDevVPN, Tự động gia hạn hằng ngày, Cho phép gia hạn qua 4G + trạng thái lần gia hạn gần nhất/tới), **App đã cài** (danh sách app, hạn chứng chỉ, gia hạn tay), **Cài đặt và Đăng nhập** (cài đặt + đăng nhập Apple ID ở đầu tab). Tab News, Sources và Trang chủ đã gỡ khỏi thanh tab; mọi điểm vào màn Sources (nút, thông báo, deep link `sidestore://source`) cũng đã gỡ — chỉ còn logic quản lý nguồn ở tầng dữ liệu.
- Giao diện tiếng Việt hoàn toàn: mọi chuỗi tĩnh trong code, SwiftUI và storyboard/XIB đã dịch (kể cả màn hình ít dùng); chỉ còn vài chuỗi mẫu chứa giá trị động lúc chạy (tên tệp, email, mã lỗi) không dịch được bằng bảng dịch.
- **Build 3 — sửa lỗi khởi động trên TrollStore (iOS 16):** app không còn yêu cầu provisioning profile khi mở lần đầu (cài TrollStore không có file này) và nút "Thử lại" không còn báo lỗi 134081 "Can't add the same store twice"; app cài kiểu này được coi là không hết hạn.
- **Build 4 — sửa lỗi đăng nhập 401 + dọn tab Cài đặt:** khi Apple từ chối cấp chứng chỉ máy (lỗi 401, xảy ra trước khi mật khẩu được gửi), app tự xoá `adi.pb` rồi thử lại 1 lần, nếu vẫn lỗi thì chuyển sang máy chủ Anisette remote (`ani.sidestore.io`) 1 lần và báo lỗi bằng tiếng Việt, không hỏi lại mật khẩu vô hạn; tab Cài đặt chỉ còn 7 mục (Đăng nhập, Tài khoản, Gia hạn app, Chẩn đoán, TechyThings, Beta, Nâng cao), đã gỡ Ủng hộ, Đổi biểu tượng app, Cách hoạt động, Ghi công, Theo dõi + 4 nút mạng xã hội; cuối trang chỉ còn Version + iOS. Ghi công SideStore/AltStore + giấy phép AGPL-3.0 vẫn giữ trong README và LICENSE của repo.
- **Build 5 — xử lý lỗi máy chủ Apple (503) + nền mận màn đăng nhập:** khi máy chủ Apple hoặc Anisette trả lỗi 5xx/trang lỗi HTML (vd lỗi 503), app báo gọn 1 câu tiếng Việt ("Máy chủ Apple tạm thời không khả dụng, thử lại sau.") và thoát vòng lặp đăng nhập, không hỏi lại mật khẩu, không tự thử lại; màn chào mừng/đăng nhập đổi nền tím sang nền mận (#7A2048 sáng / #C95B9B tối, cùng tông các app NVD cũ), màn Cài đặt vẫn giữ nền tím cũ.
- **Build 6 — fallback Anisette remote khi lỗi ADI -45063 + nền mận tab Cài đặt:** khi đăng nhập gặp lỗi ADI local trên máy (mã -45063 "Pending ADI session" — phiên ADI kẹt, chỉ hết sau khi khởi động lại máy), app không thử lại on-device nữa mà chuyển ngay sang máy chủ Anisette remote 1 lần cho lần đăng nhập đó, rồi báo gọn bằng tiếng Việt ("Không lấy được dữ liệu Anisette trên máy (phiên ADI -45063 đang kẹt, chỉ hết sau khi khởi động lại máy). Hãy khởi động lại máy rồi đăng nhập lại."); lưu ý: nếu Apple chặn provisioning giả lập thì remote cũng có thể lỗi 401 — cách sửa thật nằm ở AnisetteKit/upstream, fallback chỉ là đường vòng; tab Cài đặt và các nút (Đăng nhập, Đã hiểu, Ký lại ngay, Tiếp tục, tint tab bar) đổi sang tông mận (#7A2048 nền, #C95B9B nút nhấn), cùng tông các app NVD cũ.
- **Build 7 — sửa header Client Info + đổi máy chủ Anisette mặc định (diệt lỗi 503/401 khi đăng nhập):** từ 20/11/2026 Apple trả lỗi 503 cho mọi yêu cầu có header `X-Mme-Client-Info` chứa `macOS;` — app đổi Client Info mặc định thành `<MacBookPro18,3> <Mac OS X;26.6;25F84> ...` (chỉ đổi chuỗi này, giữ nguyên User-Agent); máy chủ Anisette mặc định đổi từ `ani.sidestore.io` (server Android-ADI, bị Apple từ chối ở bước PTM/TK với lỗi 401/-22410) sang `https://mac-ani.jkcoxson.com` (server Mac-based, đã đăng nhập được ngày 26/11) — `ani.sidestore.io` vẫn còn trong danh sách chọn tay; maintenance pass 8 đẩy 2 giá trị mặc định mới này cho máy đã cài (lưu ý: máy nào đã lưu `menuAnisetteURL` thì giá trị đã lưu vẫn thắng, phải chọn lại tay trong Cài đặt). Máy chủ `mac-ani.jkcoxson.com` là máy chủ công cộng của bên thứ ba, không thuộc NVDstore. Ghi công SideStore/AltStore + giấy phép AGPL-3.0 vẫn giữ trong README và LICENSE của repo.
- **Build 9 — fallback peer 10.7.0.1 chạy được trên đường "Cần thao tác" + gỡ hàng "Gửi phản hồi":** fallback build 8 chỉ chạy khi tắt gia hạn qua 4G nên trên máy đang bật 4G nó không bao giờ kích hoạt — bản này bỏ điều kiện đó, đường đăng ký thiết bị (bấm "Cần thao tác" → lấy UDID) giờ luôn kiểm tra sẵn sàng rồi mới thử peer `10.7.0.1:62078` khi discovery thất bại; hàng "Gửi phản hồi" (dẫn tới GitHub/Discord/email của SideStore) đã gỡ khỏi Cài đặt; đường dự phòng EMProxy/WireGuard vẫn đầy đủ trong bản build (file `SideStore.conf` + nút xuất cấu hình WireGuard) để dùng ngay nếu tunnel LocalDevVPN không chuyển tiếp.
- **Build 8 — tự thử peer 10.7.0.1 khi không dò được tunnel peer (sửa lỗi FetchUDID trên iOS 16) + gỡ mục THỬ NGHIỆM BETA:** khi minimuxer không dò được peer của tunnel LocalDevVPN (lỗi `DeviceEndpointNotInitialized` — LocalDevVPN đổi sang mô hình /32 từ 08/2026 nên auto-discovery không tìm được peer), app tự thử peer mặc định của LocalDevVPN là `10.7.0.1:62078` rồi mới báo không có thiết bị; chỉ thử khi discovery thất bại và người dùng chưa tự đặt Device IP — peer đã dò được hoặc người dùng đã đặt vẫn được ưu tiên; mục THỬ NGHIỆM BETA đã gỡ khỏi Cài đặt (máy đang ở kênh nightly được maintenance pass 9 đưa về kênh stable, kiểm tra cập nhật chỉ dùng stable); lưu ý: bản này chỉ sửa nửa dò peer — nếu bản thân tunnel không chuyển tiếp (vd dữ liệu di động làm loopback không hoạt động) thì FetchUDID vẫn có thể lỗi, bước tiếp theo là tắt dữ liệu di động hoặc dùng EMProxy/WireGuard.

- Only 3 tabs: **Manage** (Auto-enable LocalDevVPN, Daily Refresh, Allow refresh over cellular data + last/next refresh status), **Installed Apps** (installed apps, certificate expiry, manual refresh), **Settings & Sign-in** (settings + Apple ID sign-in at the top of the tab). The News, Sources and Home tabs were removed from the tab bar; every entry point into the Sources screen (buttons, toasts, the `sidestore://source` deep link) was removed too — only the source-management logic in the data layer remains.
- Fully Vietnamese interface: every static string in code, SwiftUI and storyboards/XIBs is translated (including rarely used screens); only a few templates containing runtime values (file names, emails, error details) cannot be translated through the string table.
- **Build 3 — fixed startup on TrollStore (iOS 16):** the app no longer requires a provisioning profile on first launch (TrollStore installs have none) and the "Retry" button no longer reports error 134081 "Can't add the same store twice"; such an install is treated as never expiring.
- **Build 4 — fixed sign-in 401 + cleaned up the Settings tab:** when Apple refuses to issue the machine certificate (error 401, which happens before the password is sent), the app deletes `adi.pb` and retries once, then falls back to the remote Anisette server (`ani.sidestore.io`) once and shows a Vietnamese error instead of asking for the password again; the Settings tab now has only 7 sections (Sign-in, Account, App Refresh, Diagnostics, TechyThings, Beta, Advanced) — Support, Change App Icon, How It Works, Credits, Follow + the 4 social buttons were removed, and only Version + iOS remain at the bottom. SideStore/AltStore attribution + the AGPL-3.0 licence are still kept in this repo's README and LICENSE.
- **Build 5 — handled Apple server errors (503) + plum sign-in background:** when the Apple or Anisette server returns a 5xx error or an HTML error page (e.g. error 503), the app shows one short Vietnamese message ("Máy chủ Apple tạm thời không khả dụng, thử lại sau.") and exits the sign-in loop without asking for the password again or retrying by itself; the welcome/sign-in screens changed from a purple background to plum (#7A2048 light / #C95B9B dark, matching older NVD apps), while the Settings screen keeps its old purple background.
- **Build 6 — remote Anisette fallback on local ADI error -45063 + plum Settings tab:** when sign-in hits a local on-device ADI error (code -45063 "Pending ADI session" — a stuck ADI session that only clears after rebooting the device), the app no longer retries on-device and instead falls back to the remote Anisette server once for that sign-in attempt, then shows one short Vietnamese message ("Không lấy được dữ liệu Anisette trên máy (phiên ADI -45063 đang kẹt, chỉ hết sau khi khởi động lại máy). Hãy khởi động lại máy rồi đăng nhập lại."); note: if Apple is blocking emulated provisioning, the remote server may also return 401 — the real fix sits in AnisetteKit/upstream, the fallback is only a workaround; the Settings tab and its buttons (Sign In, Got It, Resign Now, Continue, tab bar tint) changed to the plum palette (#7A2048 background, #C95B9B highlight), matching older NVD apps.
- **Build 7 — fixed the Client Info header + changed the default Anisette server (fixes sign-in 503/401):** since 20/11/2026 Apple returns error 503 for any request whose `X-Mme-Client-Info` header contains `macOS;` — the app now uses the default Client Info `<MacBookPro18,3> <Mac OS X;26.6;25F84> ...` (only this string changed, the User-Agent is untouched); the default Anisette server changed from `ani.sidestore.io` (an Android-ADI server that Apple rejects at the PTM/TK step with error 401/-22410) to `https://mac-ani.jkcoxson.com` (a Mac-based server that signed in successfully on 26/11) — `ani.sidestore.io` stays available in the manual picker; maintenance pass 8 pushes both new defaults to already-installed devices (note: a device that already saved `menuAnisetteURL` keeps its saved value and must be changed manually in Settings). The server `mac-ani.jkcoxson.com` is a public third-party server, not part of NVDstore. SideStore/AltStore attribution + the AGPL-3.0 licence are still kept in this repo's README and LICENSE.
- **Build 9 — 10.7.0.1 peer fallback now runs on the "Action Required" path + removed the "Send Feedback" row:** the build 8 fallback only ran when cellular refresh was off, so it never fired on a device with cellular refresh on — this build drops that condition, so the device-registration path (tap "Action Required" → fetch UDID) now checks readiness and then tries peer `10.7.0.1:62078` when discovery fails; the "Send Feedback" row (linking to SideStore's GitHub/Discord/email) was removed from Settings; the EMProxy/WireGuard fallback stays fully included in this build (`SideStore.conf` + the WireGuard config export button) so it can be used right away if the LocalDevVPN tunnel itself does not forward traffic.
- **Build 8 — automatic 10.7.0.1 peer fallback when tunnel peer discovery fails (fixes FetchUDID on iOS 16) + removed the Beta Testing section:** when minimuxer cannot discover the LocalDevVPN tunnel peer (`DeviceEndpointNotInitialized` — LocalDevVPN switched to a /32 address model in 08/2026, so auto-discovery finds no peer), the app tries LocalDevVPN's default peer `10.7.0.1:62078` before reporting no device; only tried after discovery fails and the user has not set a Device IP override — a discovered peer or a user-set override still wins; the Beta Testing section was removed from Settings (devices on the nightly channel are moved back to the stable channel by maintenance pass 9, and the update check now uses stable only); note: this build only fixes the discovery half — if the tunnel itself is not forwarding traffic (e.g. cellular data breaking the loopback), FetchUDID can still fail, and the next steps are turning off cellular data or using EMProxy/WireGuard.

[![Platform: iOS 15.0+](https://img.shields.io/badge/Platform-iOS%2015.0%2B-lightgrey.svg)](https://github.com/nvd29u1/NVDstore)
[![Language: Swift](https://img.shields.io/badge/Language-Swift-orange.svg)](https://github.com/nvd29u1/NVDstore)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

## Ghi công / Attribution

NVDstore dựa trên [SideStore](https://github.com/SideStore/SideStore) — bản thân SideStore là fork của [AltStore](https://github.com/rileytestut/AltStore) của Riley Testut. Bản fork này giữ nguyên giấy phép **GNU Affero General Public License v3.0** — xem `LICENSE`. Khi phát hành app, mã nguồn đã sửa đổi của bản fork này được công khai tại repo này (nghĩa vụ AGPL-3.0).

NVDstore is based on [SideStore](https://github.com/SideStore/SideStore), itself a fork of [AltStore](https://github.com/rileytestut/AltStore) by Riley Testut. This fork keeps the **GNU Affero General Public License v3.0** — see `LICENSE`. When the app is distributed, the modified source code of this fork is published in this repository (AGPL-3.0 obligation).

## Thay đổi so với bản gốc / Changes from upstream

- Tên app "NVDstore", bundle ID `com.NVD.store`, App Group `group.com.NVD.store`, logo lợn.
- Giao diện tiếng Việt hoàn toàn: `AltStore/Resources/vi.lproj/` (toàn bộ chuỗi tĩnh đã dịch; xem mục Bản 1.1).
- **Quản lý tập trung ở tab Quản lý**: công tắc Tự bật LocalDevVPN (mặc định BẬT, nối vào chế độ `useLocalVPN` sẵn có), Tự động gia hạn hằng ngày và Cho phép gia hạn qua 4G, kèm trạng thái lần gia hạn gần nhất (đọc từ `RefreshAttempt`) và lần tới.
- **Gia hạn qua 4G mặc định BẬT** (tab Quản lý → Cho phép gia hạn qua 4G): chỉ cài lại provisioning profile (vài KB), tốn rất ít dữ liệu. Cần tự tạo 2 Phím tắt `TurnOffData` / `TurnOnData` trong app Shortcuts; không dùng chung được với WireGuard EMP.
- **Tự động gia hạn hằng ngày** (tab Quản lý → Tự động gia hạn hằng ngày, mặc định BẬT): đăng ký `BGAppRefreshTask` (`com.NVD.store.dailyrefresh`), chạy lại đường gia hạn nền sẵn có và báo kết quả bằng thông báo local. iOS tự quyết thời điểm chạy nên không bảo đảm đúng giờ mỗi ngày.
- Máy chủ Anisette mặc định không đổi (On-Device Anisette mặc định BẬT).

- App name "NVDstore", bundle ID `com.NVD.store`, App Group `group.com.NVD.store`, pig logo.
- Fully Vietnamese interface: `AltStore/Resources/vi.lproj/` (all static strings translated; see Version 1.1).
- **Central management in the Manage tab**: Auto-enable LocalDevVPN (ON by default, wired to the existing `useLocalVPN` mode), Daily Refresh and Allow refresh over cellular data, plus the last refresh status (read from `RefreshAttempt`) and the next one.
- **Cellular refresh ON by default** (Manage tab → Allow refresh over cellular data): only reinstalls the provisioning profile (a few KB), uses very little data. Requires two user-created Shortcuts named `TurnOffData` / `TurnOnData`; incompatible with WireGuard EMP.
- **Automatic daily refresh** (Manage tab → Daily Refresh, ON by default): registers a `BGAppRefreshTask` (`com.NVD.store.dailyrefresh`), reuses the existing background refresh path and reports the result with a local notification. iOS decides when it runs, so it is not guaranteed to run at a fixed time every day.
- Default Anisette server unchanged (On-Device Anisette ON by default).

## Cài đặt / Installation

**Tiếng Việt:**

1. Tải file IPA ở mục [Releases](https://github.com/nvd29u1/NVDstore/releases) (bản `NVDstore-1.2-VN-pig-adhoc.ipa`).
2. Cài IPA bằng SideStore/AltStore hoặc sideload bằng chứng chỉ của bạn (cần Apple ID cá nhân).
3. Mở app lần đầu, đăng nhập Apple ID và ghép nối với máy tính theo hướng dẫn trong app (xem tài liệu gốc của SideStore).
4. Các công tắc "Tự động gia hạn hằng ngày" và "Cho phép gia hạn qua 4G" nằm ở tab Quản lý (cả hai mặc định BẬT).

**English:**

1. Download the IPA from [Releases](https://github.com/nvd29u1/NVDstore/releases) (`NVDstore-1.2-VN-pig-adhoc.ipa`).
2. Install the IPA with SideStore/AltStore, or sideload it with your own certificate (a personal Apple ID is required).
3. On first launch, sign in with your Apple ID and pair with your computer following the in-app instructions (see the upstream SideStore docs).
4. The "Daily Refresh" and "Cellular Refresh" switches live in the Manage tab (both are ON by default).

## Cách dùng / Usage

**Tiếng Việt:**

- **Gia hạn app:** app tự gia hạn các app đã cài trước khi chứng chỉ 7 ngày hết hạn. Mở app thường xuyên để iOS ưu tiên cho chạy nền.
- **Gia hạn ngay:** vào tab "App đã cài", kéo xuống để gia hạn tất cả, hoặc dùng Phím tắt "Refresh All Apps" trong app Shortcuts.
- **Cài file IPA:** mở file IPA (Chia sẻ → NVDstore) hoặc bấm nút thêm app trong tab "App đã cài".
- **Gia hạn qua 4G:** bật trong tab Quản lý → Cho phép gia hạn qua 4G. Tạo 2 Phím tắt `TurnOffData` (tắt dữ liệu di động) và `TurnOnData` (bật lại) trong app Shortcuts trước khi dùng.
- **Gia hạn hằng ngày:** bật trong tab Quản lý → Tự động gia hạn hằng ngày. App báo kết quả bằng thông báo (kể cả khi mất mạng). Trạng thái lần gia hạn gần nhất và lần tới xem ở tab Quản lý.
- **Đăng nhập Apple ID:** tab "Cài đặt", mục đầu tiên trên cùng.

**English:**

- **Refreshing apps:** the app refreshes installed apps before the 7-day development certificate expires. Open the app regularly so iOS prioritises its background runs.
- **Refresh now:** in the "Installed Apps" tab, pull down to refresh all, or use the "Refresh All Apps" shortcut in the Shortcuts app.
- **Installing an IPA file:** open the IPA file (Share → NVDstore) or tap the add button in the "Installed Apps" tab.
- **Cellular refresh:** enable it in the Manage tab → Allow refresh over cellular data. Create two Shortcuts named `TurnOffData` (turn off mobile data) and `TurnOnData` (turn it back on) in the Shortcuts app first.
- **Daily refresh:** enable it in the Manage tab → Daily Refresh. The app reports the result with a notification (including when there is no network). The last and next refresh status is shown in the Manage tab.
- **Apple ID sign-in:** the "Settings" tab, first section at the top.

## Về SideStore (bản gốc) / About SideStore (upstream)

> SideStore is an *untethered, community driven* alternative app store for non-jailbroken iOS devices

SideStore is an iOS application that allows you to sideload apps onto your iOS device with just your Apple ID. SideStore resigns apps with your personal development certificate, and then uses a [specially designed VPN](https://github.com/jkcoxson/em_proxy) in order to trick iOS into installing them. SideStore will periodically "refresh" your apps in the background, to keep their normal 7-day development period from expiring.

SideStore's goal is to provide an untethered sideloading experience. It's a community driven fork of [AltStore](https://github.com/rileytestut/AltStore), and has already implemented some of the community's most-requested features.

## Requirements

- Xcode 15+
- iOS 15+
- Rustup (`brew install rustup`)

## Project Overview

### SideStore

SideStore is a just regular, sandboxed iOS application. The AltStore app target contains the vast majority of SideStore's functionality, including all the logic for downloading and updating apps through SideStore. SideStore makes heavy use of standard iOS frameworks and technologies most iOS developers are familiar with.

### EM Proxy

[EM Proxy](https://github.com/jkcoxson/em_proxy) powers the defining feature of SideStore: untethered app installation. By leveraging a custom-built App Store app with additional entitlements ([LocalDevVPN](https://github.com/jkcoxson/LocalDevVPN)) to create the VPN tunnel for us, it allows SideStore to take advantage of [Jitterbug](https://github.com/osy/Jitterbug)'s loopback method without requiring a paid developer account.

### Minimuxer

[Minimuxer](https://github.com/jkcoxson/minimuxer) is a lockdown muxer that can run inside iOS's sandbox. It replicates Apple's usbmuxd protocol on macOS to "discover" devices to interface with LocalDevVPN on-device.

### Roxas

[Roxas](https://github.com/rileytestut/roxas) is Riley Testut's internal framework from AltStore used across many of their iOS projects, developed to simplify a variety of common tasks used in iOS development.

## Contributing/Compilation Instructions

Please see [CONTRIBUTING.md](./CONTRIBUTING.md)

## Licensing

This project is licensed under the **AGPLv3 license**.

## Hỗ trợ iOS / iOS Support

- **iOS 15.0 trở lên** (theo `IPHONEOS_DEPLOYMENT_TARGET = 15.0` trong project). Đã kiểm chứng code trên iOS 27.0 (máy của tác giả fork); các phiên bản iOS mới hơn chưa kiểm chứng.
- **iOS 15.0 and later** (per `IPHONEOS_DEPLOYMENT_TARGET = 15.0` in the project). Verified in code against iOS 27.0 (the fork author's device); newer iOS versions are untested.
