import 'package:flutter/widgets.dart';
import '../services/settings_service.dart';

class I18n {
  // Romanize Romanian (strip diacritics) per requirement
  static String _romanizeRo(String input) {
    return input
        .replaceAll('ș', 's')
        .replaceAll('ş', 's')
        .replaceAll('ț', 't')
        .replaceAll('ţ', 't')
        .replaceAll('ă', 'a')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('Ș', 'S')
        .replaceAll('Ş', 'S')
        .replaceAll('Ț', 'T')
        .replaceAll('Ţ', 'T')
        .replaceAll('Ă', 'A')
        .replaceAll('Â', 'A')
        .replaceAll('Î', 'I');
  }

  static const _k = <String, Map<String, String>>{
    // Core
    'app_title': {'hu': 'Alkalmazás', 'en': 'Application', 'ro': 'Aplicatie'},
    'home': {'hu': 'Kezdőlap', 'en': 'Home', 'ro': 'Acasa'},
    'profile': {'hu': 'Profil', 'en': 'Profile', 'ro': 'Profil'},
    'settings': {'hu': 'Beállítások', 'en': 'Settings', 'ro': 'Setari'},
    'help': {'hu': 'Súgó', 'en': 'Help', 'ro': 'Ajutor'},
    'create': {'hu': 'Létrehozás', 'en': 'Create', 'ro': 'Creeaza'},
    'search': {'hu': 'Keresés', 'en': 'Search', 'ro': 'Cauta'},
    'messages': {'hu': 'Üzenetek', 'en': 'Messages', 'ro': 'Mesaje'},
    'new_posts': {'hu': 'Új bejegyzések érhetők el', 'en': 'New posts available', 'ro': 'Sunt postari noi disponibile'},
    'reload': {'hu': 'Frissít', 'en': 'Reload', 'ro': 'Reincarca'},
    'saved': {'hu': 'Mentve', 'en': 'Saved', 'ro': 'Salvat'},
    'posted': {'hu': 'Közzétéve', 'en': 'Posted', 'ro': 'Postat'},
    'error': {'hu': 'Hiba', 'en': 'Error', 'ro': 'Eroare'},
    'theme': {'hu': 'Téma', 'en': 'Theme', 'ro': 'Tema'},
    'language': {'hu': 'Nyelv', 'en': 'Language', 'ro': 'Limba'},
    'system': {'hu': 'Rendszer', 'en': 'System', 'ro': 'Sistem'},
    'light': {'hu': 'Világos', 'en': 'Light', 'ro': 'Luminos'},
    'dark': {'hu': 'Sötét', 'en': 'Dark', 'ro': 'Intunecat'},
    // Common actions
    'ok': {'hu': 'OK', 'en': 'OK', 'ro': 'OK'},
    'cancel': {'hu': 'Mégse', 'en': 'Cancel', 'ro': 'Anuleaza'},
    'save': {'hu': 'Mentés', 'en': 'Save', 'ro': 'Salveaza'},
    'discard': {'hu': 'Elvet', 'en': 'Discard', 'ro': 'Renunta'},
    'delete': {'hu': 'Törlés', 'en': 'Delete', 'ro': 'Sterge'},
    'open': {'hu': 'Megnyitás', 'en': 'Open', 'ro': 'Deschide'},
    'edit': {'hu': 'Szerkesztés', 'en': 'Edit', 'ro': 'Editeaza'},
    'copied': {'hu': 'Másolva', 'en': 'Copied', 'ro': 'Copiat'},
    // Profile specific
    'not_authenticated': {'hu': 'Nem vagy bejelentkezve.', 'en': 'You are not authenticated.', 'ro': 'Nu esti autentificat.'},
    'profile_saved': {'hu': 'Profil mentve.', 'en': 'Profile saved.', 'ro': 'Profil salvat.'},
    'save_failed': {'hu': 'Mentés sikertelen', 'en': 'Save failed', 'ro': 'Salvare esuata'},
    'avatar_updated': {'hu': 'Avatar frissítve.', 'en': 'Avatar updated.', 'ro': 'Avatar actualizat.'},
    'banner_updated': {'hu': 'Banner frissítve.', 'en': 'Banner updated.', 'ro': 'Banner actualizat.'},
    'upload_error': {'hu': 'Feltöltési hiba', 'en': 'Upload error', 'ro': 'Eroare upload'},
    'avatar_delete_failed': {'hu': 'Avatar törlése sikertelen', 'en': 'Avatar delete failed', 'ro': 'Stergere avatar esuata'},
    'banner_delete_failed': {'hu': 'Banner törlése sikertelen', 'en': 'Banner delete failed', 'ro': 'Stergere banner esuata'},
    'invalid_session': {'hu': 'Érvénytelen/lejárt munkamenet. Jelentkezz be újra.', 'en': 'Invalid/expired session. Please sign in again.', 'ro': 'Sesiune invalida/expirata. Te rugam sa te reconectezi.'},
    'unsaved_changes': {'hu': 'Mentetlen módosítások', 'en': 'Unsaved changes', 'ro': 'Modificari nesalvate'},
    'leave_without_saving': {'hu': 'Elhagyod az oldalt mentés nélkül?', 'en': 'Leave page without saving?', 'ro': 'Vrei sa parasesti pagina fara sa salvezi?'},
    // Choosers
    'pick_from_gallery': {'hu': 'Válassz a galériából', 'en': 'Choose from gallery', 'ro': 'Alege din galerie'},
    'take_photo': {'hu': 'Készíts fotót', 'en': 'Take a photo', 'ro': 'Fa o poza'},
    'delete_avatar': {'hu': 'Avatar törlése', 'en': 'Delete avatar', 'ro': 'Sterge avatarul'},
    'zoom_avatar': {'hu': 'Nagyítás (pinch-to-zoom)', 'en': 'Zoom (pinch-to-zoom)', 'ro': 'Marire (pinch-to-zoom)'},
    'image_load_error': {'hu': 'Hiba a kép betöltésekor', 'en': 'Error loading image', 'ro': 'Eroare la incarcare imagine'},
    'pick_banner': {'hu': 'Válassz bannert', 'en': 'Choose banner', 'ro': 'Alege bannerul'},
    'delete_banner': {'hu': 'Banner törlése', 'en': 'Delete banner', 'ro': 'Sterge bannerul'},
    'banner_load_error': {'hu': 'Hiba a banner betöltésekor', 'en': 'Error loading banner', 'ro': 'Eroare la incarcare banner'},
    'edit_banner': {'hu': 'Banner szerkesztése', 'en': 'Edit banner', 'ro': 'Editeaza bannerul'},
    'no_banner': {'hu': 'Nincs beállított banner', 'en': 'No banner set', 'ro': 'Fara banner setat'},
    // Settings bits
    'stickers': {'hu': 'Matricák', 'en': 'Stickers', 'ro': 'Stickere'},
    'choose_sticker': {'hu': 'Válassz matricát', 'en': 'Choose a sticker', 'ro': 'Alege un sticker'},
    'remove': {'hu': 'Eltávolítás', 'en': 'Remove', 'ro': 'Sterge'},
    'reduce_motion': {'hu': 'Animációk csökkentése (minimális effektusok)', 'en': 'Reduce motion (minimal effects)', 'ro': 'Reduce motion (efecte minime)'},
    'halo_power': {'hu': 'Halo ereje', 'en': 'Halo power', 'ro': 'Puterea haloului'},
    'no_stickers': {'hu': 'Nincs elérhető matrica. Adj hozzá PNG-ket az assets/stickers mappába.', 'en': 'No stickers available. Add PNGs to assets/stickers.', 'ro': 'Nu exista stickere disponibile. Adauga PNG-uri in assets/stickers.'},
    'social_media': {'hu': 'Közösségi média', 'en': 'Social media', 'ro': 'Social media'},
    'edit_link': {'hu': 'Link szerkesztése', 'en': 'Edit link', 'ro': 'Editeaza: link'},
    'link_hint': {'hu': 'Link vagy @felhasználó (pl. https://..., @user, user)', 'en': 'Link or @handle (e.g., https://..., @user, user)', 'ro': 'Link sau @handle (ex. https://..., @user, user)'},
    'open_link': {'hu': 'Megnyitás', 'en': 'Open', 'ro': 'Deschide'},
    'link_copied': {'hu': 'Link másolva.', 'en': 'Link copied.', 'ro': 'Link copiat.'},
  };

  static String t(BuildContext context, String key) {
    final code = SettingsController.instance.locale?.languageCode ??
        Localizations.localeOf(context).languageCode;
    final m = _k[key];
    if (m == null) return key;
    // Default/fallback is Romanian without diacritics
    final ro = _romanizeRo(m['ro'] ?? '');
    if (code == 'hu') return m['hu'] ?? ro;
    if (code == 'en') return m['en'] ?? ro;
    return ro; // any other -> Romanian (romanized)
  }
}

