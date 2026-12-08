# SANDTABLE — Başlangıç Rehberi

## Önce oku
1. `CLAUDE.md` — çalışma kuralları.
2. `README.md` — proje özeti ve güncel durum.
3. `GDD.md` — vizyon, oyun döngüsü, WEGO örneği ve MVP kapsamı.
4. `DECISIONS.md` — kabul edilen, onay bekleyen ve açık kararlar.
5. `ROADMAP.md` — M0–M6 aşamaları ve kabul kriterleri.
6. `PROGRESS.md` — gerçek durum.
7. Göreve göre `ARCHITECTURE.md`, `SIM_MODEL.md`, `BATTLE_SPEC.md`, `ART_BIBLE.md` veya `BATTLE_CATALOG.md`.

## Projenin özeti
SANDTABLE, tarihî savaşları WEGO sistemiyle oynatan ve savaş sonrasında taktiksel öğrenme sağlayan, mobile-first, yüksek kaliteli hand-painted 2D bir taktik-strateji oyunudur. İlk hedef yalnızca Cannae için küçük ama kaliteli bir vertical slice'tır; öğretim hedefi çift taraflı kuşatmadır (double envelopment).

## Şu anki durum
M0 (dokümantasyon) aşamasındayız. Godot projesi, kod veya asset yok. Bir sonraki aşama M1 (görsel ve dokunmatik prototip) ancak Utku'nun onayıyla başlar.

## Temel ilkeler
- Önce mevcut repository'yi incele; mevcut dosyaları ve kodu koru.
- Kopya doküman üretme; ilgili mevcut belgeyi güncelle.
- MVP kapsamını izinsiz büyütme.
- Simülasyon ile görsel katmanı ayır; animasyon sonucu değiştirmez.
- Deterministik ve test edilebilir sistem kur.
- Mobil dokunmatik kullanımı ilk günden dikkate al (yatay ekran, safe area, büyük dokunma alanları).
- Tarihî iddiaları kaynaklandır; tartışmalı konuları belirt.
- Test etmediğin işi tamamlanmış gösterme.

## İlk teknik hedef (M1)
Küçük savaş alanı, bir animasyonlu piyade, dokunmatik seçim/hareket/yön, kamera pan/zoom, yatay ve safe-area uyumlu UI, tek iş parçacıklı Web export, HTTPS üzerinde gerçek iPhone Safari testi. Bu prototip onaylanmadan büyük asset üretimine geçme.

## Görev raporu
Her görev sonunda yapılanları, değişen dosyaları, testleri ve sonuçlarını, tamamlanmayan işleri, riskleri ve sıradaki küçük adımı bildir.
