# NVD SideStore

> **Bản cá nhân hoá của [SideStore](https://github.com/SideStore/SideStore) (nhánh `develop`): đổi thương hiệu thành NVD SideStore, giao diện tiếng Việt, gia hạn qua 4G mặc định BẬT và tự động gia hạn hằng ngày.**
>
> A personalised fork of [SideStore](https://github.com/SideStore/SideStore) (`develop` branch): rebranded as NVD SideStore, Vietnamese interface, cellular refresh ON by default, and automatic daily refresh.

[![Platform: iOS 15.0+](https://img.shields.io/badge/Platform-iOS%2015.0%2B-lightgrey.svg)](https://github.com/nvd29u1/NVD-SideStore)
[![Language: Swift](https://img.shields.io/badge/Language-Swift-orange.svg)](https://github.com/nvd29u1/NVD-SideStore)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

## Ghi công / Attribution

NVD SideStore dựa trên [SideStore](https://github.com/SideStore/SideStore) — bản thân SideStore là fork của [AltStore](https://github.com/rileytestut/AltStore) của Riley Testut. Bản fork này giữ nguyên giấy phép **GNU Affero General Public License v3.0** — xem `LICENSE`. Khi phát hành app, mã nguồn đã sửa đổi của bản fork này được công khai tại repo này (nghĩa vụ AGPL-3.0).

NVD SideStore is based on [SideStore](https://github.com/SideStore/SideStore), itself a fork of [AltStore](https://github.com/rileytestut/AltStore) by Riley Testut. This fork keeps the **GNU Affero General Public License v3.0** — see `LICENSE`. When the app is distributed, the modified source code of this fork is published in this repository (AGPL-3.0 obligation).

## Thay đổi so với bản gốc / Changes from upstream

- Tên app "NVD SideStore", bundle ID `com.NVD.sidestore`, App Group `group.com.NVD.sidestore`, logo lợn.
- Giao diện tiếng Việt: `AltStore/Resources/vi.lproj/` (464/597 chuỗi gốc đã dịch, ~78%).
- **Gia hạn qua 4G mặc định BẬT** (Cài đặt → Gia hạn qua 4G): chỉ cài lại provisioning profile (vài KB), tốn rất ít dữ liệu. Cần tự tạo 2 Phím tắt `TurnOffData` / `TurnOnData` trong app Shortcuts; không dùng chung được với WireGuard EMP.
- **Tự động gia hạn hằng ngày** (Cài đặt → Gia hạn hằng ngày, mặc định BẬT): đăng ký `BGAppRefreshTask` (`com.NVD.sidestore.dailyrefresh`), chạy lại đường gia hạn nền sẵn có và báo kết quả bằng thông báo local. iOS tự quyết thời điểm chạy nên không bảo đảm đúng giờ mỗi ngày.
- Máy chủ Anisette mặc định không đổi (On-Device Anisette mặc định BẬT).

- App name "NVD SideStore", bundle ID `com.NVD.sidestore`, App Group `group.com.NVD.sidestore`, pig logo.
- Vietnamese interface: `AltStore/Resources/vi.lproj/` (464/597 original strings translated, ~78%).
- **Cellular refresh ON by default** (Settings → Cellular Refresh): only reinstalls the provisioning profile (a few KB), uses very little data. Requires two user-created Shortcuts named `TurnOffData` / `TurnOnData`; incompatible with WireGuard EMP.
- **Automatic daily refresh** (Settings → Daily Refresh, ON by default): registers a `BGAppRefreshTask` (`com.NVD.sidestore.dailyrefresh`), reuses the existing background refresh path and reports the result with a local notification. iOS decides when it runs, so it is not guaranteed to run at a fixed time every day.
- Default Anisette server unchanged (On-Device Anisette ON by default).

## Cài đặt / Installation

**Tiếng Việt:**

1. Tải file IPA ở mục [Releases](https://github.com/nvd29u1/NVD-SideStore/releases) (bản `NVD-SideStore-1.0-VN-pig-adhoc.ipa`).
2. Cài IPA bằng SideStore/AltStore hoặc sideload bằng chứng chỉ của bạn (cần Apple ID cá nhân).
3. Mở app lần đầu, đăng nhập Apple ID và ghép nối với máy tính theo hướng dẫn trong app (xem tài liệu gốc của SideStore).
4. Bật "Gia hạn hằng ngày" và "Gia hạn qua 4G" trong Cài đặt (cả hai mặc định BẬT).

**English:**

1. Download the IPA from [Releases](https://github.com/nvd29u1/NVD-SideStore/releases) (`NVD-SideStore-1.0-VN-pig-adhoc.ipa`).
2. Install the IPA with SideStore/AltStore, or sideload it with your own certificate (a personal Apple ID is required).
3. On first launch, sign in with your Apple ID and pair with your computer following the in-app instructions (see the upstream SideStore docs).
4. Enable "Daily Refresh" and "Cellular Refresh" in Settings (both are ON by default).

## Cách dùng / Usage

**Tiếng Việt:**

- **Gia hạn app:** app tự gia hạn các app đã cài trước khi chứng chỉ 7 ngày hết hạn. Mở app thường xuyên để iOS ưu tiên cho chạy nền.
- **Gia hạn ngay:** vào tab "Ứng dụng của tôi", kéo xuống để gia hạn tất cả, hoặc dùng Phím tắt "Refresh All Apps" trong app Shortcuts.
- **Gia hạn qua 4G:** bật trong Cài đặt → Gia hạn qua 4G. Tạo 2 Phím tắt `TurnOffData` (tắt dữ liệu di động) và `TurnOnData` (bật lại) trong app Shortcuts trước khi dùng.
- **Gia hạn hằng ngày:** bật trong Cài đặt → Gia hạn hằng ngày. App báo kết quả bằng thông báo (kể cả khi mất mạng).

**English:**

- **Refreshing apps:** the app refreshes installed apps before the 7-day development certificate expires. Open the app regularly so iOS prioritises its background runs.
- **Refresh now:** in the "My Apps" tab, pull down to refresh all, or use the "Refresh All Apps" shortcut in the Shortcuts app.
- **Cellular refresh:** enable it in Settings → Cellular Refresh. Create two Shortcuts named `TurnOffData` (turn off mobile data) and `TurnOnData` (turn it back on) in the Shortcuts app first.
- **Daily refresh:** enable it in Settings → Daily Refresh. The app reports the result with a notification (including when there is no network).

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
