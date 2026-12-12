// Loom's Firefox look (chrome/): Firefox reads userChrome.css only with the first; the translucency needs the second
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.tabs.allow_transparent_browser", true);
