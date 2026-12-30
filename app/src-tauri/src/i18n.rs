//! Texts the shell shows itself (tray menu, tray tooltip, notifications), in the language the
//! UI uses. The main window reports its language (`set_ui_language`), which already resolves
//! "same as the system" the way the rest of the UI does.

use std::sync::RwLock;

static LANGUAGE: RwLock<String> = RwLock::new(String::new());

/// Remembers the UI language; returns whether it changed.
pub fn set_language(code: &str) -> bool {
    let mut lang = LANGUAGE.write().unwrap_or_else(|e| e.into_inner());
    if *lang == code {
        return false;
    }
    *lang = code.to_string();
    true
}

/// `key` (the English text) in the UI language, with `{name}` placeholders filled in.
pub fn tr(key: &str, vars: &[(&str, &str)]) -> String {
    let lang = LANGUAGE.read().unwrap_or_else(|e| e.into_inner()).clone();
    let mut text = lookup(&lang, key).unwrap_or(key).to_string();
    for (name, value) in vars {
        text = text.replace(&format!("{{{name}}}"), value);
    }
    text
}

fn lookup(lang: &str, key: &str) -> Option<&'static str> {
    let row = TEXTS.iter().find(|row| row[0] == key)?;
    let column = match lang {
        "ar" => 1,
        _ => return None,
    };
    Some(row[column])
}

/// English and Arabic.
const TEXTS: &[[&str; 2]] = &[
    [
        "MP4 skipped. Original kept",
        "لم يُنشأ ملف MP4. بقي الملف الأصلي",
    ],
    [
        "MP4 saved. Could not remove original",
        "حُفظ ملف MP4. تعذّر حذف الملف الأصلي",
    ],
    [
        "Open MeroDM to cancel it.",
        "افتح MeroDM للإلغاء.",
    ],
    [
        "The computer will sleep in {secs} s",
        "سيدخل الكمبيوتر في وضع السكون خلال {secs} ث",
    ],
    [
        "The computer will hibernate in {secs} s",
        "سيدخل الكمبيوتر في وضع الإسبات خلال {secs} ث",
    ],
    [
        "The computer will shut down in {secs} s",
        "سيُوقَف تشغيل الكمبيوتر خلال {secs} ث",
    ],
    [
        "Open MeroDM",
        "فتح MeroDM",
    ],
    [
        "Add URL…",
        "إضافة رابط…",
    ],
    [
        "Pause all",
        "إيقاف الكل مؤقتًا",
    ],
    [
        "Resume all",
        "استئناف الكل",
    ],
    [
        "Speed limiter",
        "محدد السرعة",
    ],
    [
        "Mini window",
        "نافذة مصغرة",
    ],
    [
        "Drop zone",
        "منطقة الإفلات",
    ],
    [
        "Progress windows",
        "نوافذ التقدّم",
    ],
    [
        "Hide tray icon",
        "إخفاء الأيقونة",
    ],
    [
        "Hide menu bar icon",
        "إخفاء أيقونة شريط القوائم",
    ],
    [
        "Quit MeroDM",
        "إنهاء MeroDM",
    ],
    [
        "MeroDM — idle",
        "MeroDM — خامل",
    ],
    [
        "MeroDM — {count} downloading · {speed}",
        "MeroDM — {count} قيد التنزيل · {speed}",
    ],
    [
        "Download added",
        "تمت إضافة التنزيل",
    ],
    [
        "Download complete",
        "اكتمل التنزيل",
    ],
    [
        "Download failed",
        "فشل التنزيل",
    ],
    [
        "Queue finished",
        "انتهت قائمة الانتظار",
    ],
    [
        "{name} has no more downloads.",
        "لم يعد في {name} أي تنزيلات.",
    ],
    [
        "Added to the list",
        "أضيف إلى القائمة",
    ],
    [
        "Downloading in the browser",
        "يجري التنزيل في المتصفح",
    ],
    [
        "{host} lets only a web browser download this file, so the browser is downloading it.",
        "يسمح {host} لمتصفح الويب فقط بتنزيل هذا الملف، لذا يتولى المتصفح تنزيله.",
    ],
    [
        "Conversion finished",
        "اكتمل التحويل",
    ],
    [
        "Smaller file ready",
        "الملف الأصغر جاهز",
    ],
    [
        "ZIP file ready",
        "ملف ZIP جاهز",
    ],
    [
        "Conversion failed",
        "فشل التحويل",
    ],
];

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_row_keeps_the_placeholders() {
        let names = |s: &str| {
            let mut v: Vec<String> = s
                .split('{')
                .skip(1)
                .filter_map(|p| p.split_once('}').map(|(n, _)| n.to_string()))
                .collect();
            v.sort();
            v
        };
        for row in TEXTS {
            for text in &row[1..] {
                assert_eq!(names(text), names(row[0]), "{text}");
                assert!(!text.trim().is_empty());
            }
        }
    }

    #[test]
    fn translates_and_falls_back_to_english() {
        set_language("ar");
        assert_eq!(tr("Pause all", &[]), "إيقاف الكل مؤقتًا");
        assert_eq!(tr("Something new", &[]), "Something new");
        set_language("en");
        assert_eq!(tr("Pause all", &[]), "Pause all");
        set_language("cs");
        assert_eq!(tr("Pause all", &[]), "Pause all");
        set_language("");
        assert_eq!(tr("Pause all", &[]), "Pause all");
    }
}
