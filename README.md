# Mini Katalog Uygulaması 🛍️

iOS Swift ile geliştirilmiş basit bir ürün kataloğu uygulaması. Mobil Uygulama Geliştirme staj bitirme projesi.

## Ekranlar

| Ana Sayfa (Grid) | Ürün Detayı | Sepet |
|---|---|---|
| Ürün listesi, arama | Fiyat, açıklama, sepete ekle | Ürünler, toplam fiyat |

## Özellikler

- UICollectionView ile 2 kolonlu ürün grid görünümü
- UINavigationController ile sayfa geçişleri
- Ürün detay ekranına argüman aktarımı
- DummyJSON API'sinden gerçek ürün verileri
- Product model sınıfı (Codable / JSON)
- Anlık arama ve filtreleme (UISearchController)
- Sepet yönetimi (CartManager singleton, NotificationCenter)
- Sepetten kaydırarak silme
- Haptic feedback

## Mimari

```
MiniKatalog/
├── Models/
│   ├── Product.swift          # Codable model
│   ├── ProductService.swift   # API katmanı
│   └── CartManager.swift      # Sepet state yönetimi
├── Views/
│   ├── ProductCell.swift      # CollectionView hücresi
│   └── CartCell.swift         # TableView hücresi
├── Controllers/
│   ├── HomeViewController.swift        # Ana ekran
│   ├── ProductDetailViewController.swift # Detay ekranı
│   └── CartViewController.swift        # Sepet ekranı
├── AppDelegate.swift
└── Info.plist
```

## Gereksinimler

- Xcode 15+
- iOS 16.0+
- Swift 5.9+
- İnternet bağlantısı (DummyJSON API)

## Çalıştırma Adımları

```bash
git clone https://github.com/KULLANICI_ADIN/mini-katalog-app
cd mini-katalog-app
open MiniKatalog.xcodeproj
```

Xcode açıldıktan sonra:
1. Hedef simülatörü veya fiziksel cihazı seçin
2. `Cmd + R` ile çalıştırın

> Not: Fiziksel cihazda çalıştırmak için Xcode'da Apple Developer hesabınızla `Signing & Capabilities` bölümünden imzalama yapmanız gerekir.

## Kullanılan API

[DummyJSON](https://dummyjson.com/products) — Ücretsiz, kayıt gerektirmeyen test API'si.

## Teknolojiler

`Swift 5` · `UIKit` · `URLSession` · `UICollectionView` · `UITableView` · `UINavigationController` · `NotificationCenter` · `Codable`
