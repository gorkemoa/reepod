import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import '../utils/logger_util.dart';

/// Yerel bildirim servisi
/// Görsel üretimi ve düzenleme işlemleri için bildirim gönderir
class NotificationService {
  static final Logger _logger = Logger();
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// Bildirim servisini başlat
  static Future<void> initialize() async {
    try {
      _logger.i('Bildirim servisi başlatılıyor...');

      // Android ayarları
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS ayarları
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Android için bildirim izni iste
      await _requestPermissions();

      // iOS için bildirim izinlerini iste
      await _requestIOSPermissions();

      _logger.i('Bildirim servisi başarıyla başlatıldı');
    } catch (e) {
      _logger.e('Bildirim servisi başlatma hatası: $e');
      LoggerUtil.error('Notification service initialization error', e);
    }
  }

  /// Android için bildirim izinlerini iste
  static Future<void> _requestPermissions() async {
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
        await androidImplementation.requestExactAlarmsPermission();
      }
    } catch (e) {
      _logger.e('Bildirim izni hatası: $e');
      LoggerUtil.error('Notification permission error', e);
    }
  }

  /// iOS için bildirim izinlerini iste
  static Future<void> _requestIOSPermissions() async {
    try {
      _logger.i('iOS bildirim izinleri isteniyor...');

      // iOS için bildirim izinlerini iste
      await _notifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);

      _logger.i('iOS bildirim izinleri başarıyla alındı');
    } catch (e) {
      _logger.e('iOS bildirim izinleri hatası: $e');
      LoggerUtil.error('iOS notification permissions error', e);
    }
  }

  /// Bildirim servisinin başlatılıp başlatılmadığını kontrol et
  static Future<bool> _isInitialized() async {
    try {
      // Basit bir test çağrısı yaparak servisin çalışıp çalışmadığını kontrol et
      await _notifications.getNotificationAppLaunchDetails();
      return true;
    } catch (e) {
      _logger.w('Bildirim servisi başlatılmamış: $e');
      return false;
    }
  }

  /// Bildirime tıklandığında çağrılır
  static void _onNotificationTapped(NotificationResponse response) {
    _logger.i('Bildirime tıklandı: ${response.payload}');
    _logger.i('Bildirim aksiyonu: ${response.actionId}');

    // Bildirim aksiyonlarına göre işlem yap
    switch (response.actionId) {
      case 'VIEW_RESULT':
        _logger.i('Sonucu görüntüle aksiyonu seçildi');
        // Burada uygulamayı açıp sonucu gösterme işlemi yapılabilir
        break;
      default:
        _logger.i('Bildirime tıklandı, payload: ${response.payload}');
        // Burada bildirime tıklandığında yapılacak işlemler
        break;
    }
  }

  /// Görsel üretimi başladığında bildirim gönder
  static Future<void> showImageGenerationStarted({
    required String model,
    required String prompt,
  }) async {
    try {
      _logger.i('Görsel üretimi başladı bildirimi gönderiliyor...');

      // Bildirim servisinin başlatılıp başlatılmadığını kontrol et
      if (!await _isInitialized()) {
        _logger.w('Bildirim servisi başlatılmamış, bildirim gönderilmiyor');
        return;
      }

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'image_generation',
            'Görsel Üretimi',
            channelDescription: 'Görsel üretimi ve düzenleme bildirimleri',
            importance: Importance.low,
            priority: Priority.low,
            showWhen: true,
            ongoing: true,
            autoCancel: false,
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: 'IMAGE_GENERATION',
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        1,
        'Görseliniz oluşturuluyor...',
        '$model ile görsel üretimi başladı',
        details,
        payload: 'image_generation_started',
      );

      _logger.i('Görsel üretimi başladı bildirimi gönderildi');
    } catch (e) {
      _logger.e('Görsel üretimi başladı bildirimi hatası: $e');
      LoggerUtil.error('Image generation started notification error', e);
    }
  }

  /// Görsel düzenleme başladığında bildirim gönder
  static Future<void> showImageEditingStarted({
    required String model,
    required String prompt,
  }) async {
    try {
      _logger.i('Görsel düzenleme başladı bildirimi gönderiliyor...');

      // Bildirim servisinin başlatılıp başlatılmadığını kontrol et
      if (!await _isInitialized()) {
        _logger.w('Bildirim servisi başlatılmamış, bildirim gönderilmiyor');
        return;
      }

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'image_editing',
            'Görsel Düzenleme',
            channelDescription: 'Görsel düzenleme bildirimleri',
            importance: Importance.low,
            priority: Priority.low,
            showWhen: true,
            ongoing: true,
            autoCancel: false,
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: 'IMAGE_EDITING',
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        2,
        'Görseliniz düzenleniyor...',
        '$model ile görsel düzenleme başladı',
        details,
        payload: 'image_editing_started',
      );

      _logger.i('Görsel düzenleme başladı bildirimi gönderildi');
    } catch (e) {
      _logger.e('Görsel düzenleme başladı bildirimi hatası: $e');
      LoggerUtil.error('Image editing started notification error', e);
    }
  }

  /// Görsel üretimi tamamlandığında bildirim gönder
  static Future<void> showImageGenerationCompleted({
    required String model,
    required bool success,
    String? errorMessage,
  }) async {
    try {
      _logger.i('Görsel üretimi tamamlandı bildirimi gönderiliyor...');

      // Bildirim servisinin başlatılıp başlatılmadığını kontrol et
      if (!await _isInitialized()) {
        _logger.w('Bildirim servisi başlatılmamış, bildirim gönderilmiyor');
        return;
      }

      // Önceki bildirimi kapat
      await _notifications.cancel(1);

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'image_generation',
            'Görsel Üretimi',
            channelDescription: 'Görsel üretimi ve düzenleme bildirimleri',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            autoCancel: true,
            enableVibration: true,
            playSound: true,
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: 'IMAGE_GENERATION',
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      if (success) {
        await _notifications.show(
          3,
          'Görseliniz hazır! 🎨',
          '$model ile görsel başarıyla oluşturuldu',
          details,
          payload: 'image_generation_completed',
        );
      } else {
        await _notifications.show(
          3,
          'Görsel oluşturulamadı ❌',
          errorMessage ?? 'Bilinmeyen hata oluştu',
          details,
          payload: 'image_generation_failed',
        );
      }

      _logger.i('Görsel üretimi tamamlandı bildirimi gönderildi');
    } catch (e) {
      _logger.e('Görsel üretimi tamamlandı bildirimi hatası: $e');
      LoggerUtil.error('Image generation completed notification error', e);
    }
  }

  /// Görsel düzenleme tamamlandığında bildirim gönder
  static Future<void> showImageEditingCompleted({
    required String model,
    required bool success,
    String? errorMessage,
  }) async {
    try {
      _logger.i('Görsel düzenleme tamamlandı bildirimi gönderiliyor...');

      // Bildirim servisinin başlatılıp başlatılmadığını kontrol et
      if (!await _isInitialized()) {
        _logger.w('Bildirim servisi başlatılmamış, bildirim gönderilmiyor');
        return;
      }

      // Önceki bildirimi kapat
      await _notifications.cancel(2);

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'image_editing',
            'Görsel Düzenleme',
            channelDescription: 'Görsel düzenleme bildirimleri',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            autoCancel: true,
            enableVibration: true,
            playSound: true,
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: 'IMAGE_EDITING',
      );

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      if (success) {
        await _notifications.show(
          4,
          'Görseliniz düzenlendi! ✨',
          '$model ile görsel başarıyla düzenlendi',
          details,
          payload: 'image_editing_completed',
        );
      } else {
        await _notifications.show(
          4,
          'Görsel düzenlenemedi ❌',
          errorMessage ?? 'Bilinmeyen hata oluştu',
          details,
          payload: 'image_editing_failed',
        );
      }

      _logger.i('Görsel düzenleme tamamlandı bildirimi gönderildi');
    } catch (e) {
      _logger.e('Görsel düzenleme tamamlandı bildirimi hatası: $e');
      LoggerUtil.error('Image editing completed notification error', e);
    }
  }

  /// Tüm bildirimleri temizle
  static Future<void> clearAllNotifications() async {
    try {
      await _notifications.cancelAll();
      _logger.i('Tüm bildirimler temizlendi');
    } catch (e) {
      _logger.e('Bildirim temizleme hatası: $e');
      LoggerUtil.error('Clear notifications error', e);
    }
  }
}
