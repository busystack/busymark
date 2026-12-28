#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#include <busystack_git_flutter/busystack_git_flutter_plugin.h>
#include <gdk-pixbuf/gdk-pixbuf.h>
#include <handy.h>
#include <cstring>

#include "asset_input_host.h"
#include "audio_player_host.h"
#include "flutter/generated_plugin_registrant.h"
#include "gtk_accent_host.h"
#include "linux_chrome_host.h"
#include "native_menu_host.h"
#include "rich_clipboard_host.h"
#include "save_chooser_host.h"
#include "secure_credential_host.h"
#include "video_player_host.h"
#include "web_render_host.h"
#include "writerside_dialog_host.h"

constexpr char kApplicationDisplayName[] = "BusyMark";
constexpr char kLegacyYaruWindowShadowCompatibilityCss[] =
    "window#busymark-window:not(.solid-csd):not(.maximized):"
    "not(.fullscreen):not(.tiled):not(.tiled-top):not(.tiled-right):"
    "not(.tiled-bottom):not(.tiled-left) > decoration {"
    "box-shadow: 0 3px 9px 1px rgba(0,0,0,0.5);"
    "}"
    "window#busymark-window:not(.solid-csd):not(.maximized):"
    "not(.fullscreen):not(.tiled):not(.tiled-top):not(.tiled-right):"
    "not(.tiled-bottom):not(.tiled-left) > decoration:backdrop {"
    "box-shadow: 0 3px 9px 1px transparent,"
    "0 2px 6px 2px rgba(0,0,0,0.2);"
    "}"
    "window#busymark-window.tiled:not(.solid-csd):not(.maximized):"
    "not(.fullscreen) > decoration,"
    "window#busymark-window.tiled-top:not(.solid-csd):not(.maximized):"
    "not(.fullscreen) > decoration,"
    "window#busymark-window.tiled-right:not(.solid-csd):not(.maximized):"
    "not(.fullscreen) > decoration,"
    "window#busymark-window.tiled-bottom:not(.solid-csd):not(.maximized):"
    "not(.fullscreen) > decoration,"
    "window#busymark-window.tiled-left:not(.solid-csd):not(.maximized):"
    "not(.fullscreen) > decoration {"
    "box-shadow: 0 0 0 20px transparent;"
    "}";

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  BusyMarkGtkAccentHost* gtk_accent_host;
  BusyMarkLinuxChromeHost* chrome_host;
  FlMethodChannel* native_menu_channel;
  FlMethodChannel* writerside_dialog_channel;
  FlMethodChannel* save_chooser_channel;
  FlMethodChannel* asset_input_channel;
  FlMethodChannel* secure_credential_channel;
  FlMethodChannel* rich_clipboard_channel;
  BusyMarkWebRenderHost* visualization_host;
  BusyMarkVideoPlayerHost* video_player_host;
  BusyMarkAudioPlayerHost* audio_player_host;
  GtkCssProvider* native_surface_css_provider;
  GtkWindow* main_window;
  GtkWidget* flutter_view;
  GtkWidget* flutter_overlay;
};
G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

static GdkPixbuf* load_application_icon_at_size(gint size) {
  g_autofree gchar* executable_path =
      g_file_read_link("/proc/self/exe", nullptr);
  if (executable_path == nullptr) {
    return nullptr;
  }

  g_autofree gchar* executable_dir = g_path_get_dirname(executable_path);
  g_autofree gchar* icon_path =
      g_build_filename(executable_dir, "data", "flutter_assets", "assets",
                       "branding", "busymark_logo.svg", nullptr);

  g_autoptr(GError) error = nullptr;
  GdkPixbuf* icon =
      gdk_pixbuf_new_from_file_at_size(icon_path, size, size, &error);
  if (icon == nullptr) {
    const gchar* message = error != nullptr ? error->message : "unknown error";
    g_warning("Failed to load application icon: %s", message);
  }
  return icon;
}

static GdkPixbuf* load_application_icon() {
  return load_application_icon_at_size(256);
}

static gboolean gtk_theme_exists_in_data_dir(const gchar* data_dir,
                                             const gchar* theme_name) {
  if (data_dir == nullptr || theme_name == nullptr || theme_name[0] == '\0') {
    return FALSE;
  }
  g_autofree gchar* css_path =
      g_build_filename(data_dir, "themes", theme_name, "gtk-3.0", "gtk.css",
                       nullptr);
  return g_file_test(css_path, G_FILE_TEST_IS_REGULAR);
}

static gboolean gtk_theme_exists(const gchar* theme_name) {
  if (gtk_theme_exists_in_data_dir(g_get_user_data_dir(), theme_name)) {
    return TRUE;
  }
  const gchar* const* data_dirs = g_get_system_data_dirs();
  for (gint i = 0; data_dirs != nullptr && data_dirs[i] != nullptr; ++i) {
    if (gtk_theme_exists_in_data_dir(data_dirs[i], theme_name)) {
      return TRUE;
    }
  }
  return FALSE;
}

static gboolean icon_theme_exists_in_data_dir(const gchar* data_dir,
                                              const gchar* theme_name) {
  if (data_dir == nullptr || theme_name == nullptr || theme_name[0] == '\0') {
    return FALSE;
  }
  g_autofree gchar* index_path =
      g_build_filename(data_dir, "icons", theme_name, "index.theme", nullptr);
  return g_file_test(index_path, G_FILE_TEST_IS_REGULAR);
}

static gboolean icon_theme_exists(const gchar* theme_name) {
  if (icon_theme_exists_in_data_dir(g_get_user_data_dir(), theme_name)) {
    return TRUE;
  }
  const gchar* const* data_dirs = g_get_system_data_dirs();
  for (gint i = 0; data_dirs != nullptr && data_dirs[i] != nullptr; ++i) {
    if (icon_theme_exists_in_data_dir(data_dirs[i], theme_name)) {
      return TRUE;
    }
  }
  return FALSE;
}

static const gchar* available_gtk_theme_fallback(gboolean prefer_dark) {
  const gchar* primary = prefer_dark ? "Yaru-dark" : "Yaru";
  if (gtk_theme_exists(primary)) {
    return primary;
  }
  const gchar* secondary = prefer_dark ? "Adwaita-dark" : "Adwaita";
  return gtk_theme_exists(secondary) ? secondary : nullptr;
}

static const gchar* available_icon_theme_fallback(gboolean prefer_dark) {
  const gchar* primary = prefer_dark ? "Yaru-dark" : "Yaru";
  if (icon_theme_exists(primary)) {
    return primary;
  }
  return icon_theme_exists("Adwaita") ? "Adwaita" : nullptr;
}

static void set_gtk_theme_preference(gboolean prefer_dark) {
  GtkSettings* settings = gtk_settings_get_default();
  if (settings != nullptr) {
    g_object_set(settings, "gtk-application-prefer-dark-theme", prefer_dark,
                 nullptr);

    g_autofree gchar* theme_name = nullptr;
    g_object_get(settings, "gtk-theme-name", &theme_name, nullptr);
    const gchar* fallback = available_gtk_theme_fallback(prefer_dark);
    if (fallback != nullptr && !gtk_theme_exists(theme_name)) {
      g_object_set(settings, "gtk-theme-name", fallback, nullptr);
    }

    g_autofree gchar* icon_theme_name = nullptr;
    g_object_get(settings, "gtk-icon-theme-name", &icon_theme_name, nullptr);
    const gchar* icon_fallback = available_icon_theme_fallback(prefer_dark);
    if (icon_fallback != nullptr && !icon_theme_exists(icon_theme_name)) {
      g_object_set(settings, "gtk-icon-theme-name", icon_fallback, nullptr);
    }
  }
}

static gboolean uses_legacy_yaru_window_shadow() {
  GtkSettings* settings = gtk_settings_get_default();
  if (settings == nullptr) {
    return FALSE;
  }

  g_autofree gchar* theme_name = nullptr;
  g_object_get(settings, "gtk-theme-name", &theme_name, nullptr);
  if (theme_name == nullptr) {
    return FALSE;
  }

  g_autofree gchar* normalized_theme = g_ascii_strdown(theme_name, -1);
  const gboolean is_yaru =
      g_strcmp0(normalized_theme, "yaru") == 0 ||
      g_str_has_prefix(normalized_theme, "yaru-");
  return is_yaru && strstr(normalized_theme, "highcontrast") == nullptr &&
         strstr(normalized_theme, "high-contrast") == nullptr;
}

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication*, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

static void shutdown_owned_media(MyApplication* self) {
  if (self->visualization_host != nullptr)
    busymark_web_render_host_shutdown(self->visualization_host);
  if (self->video_player_host != nullptr)
    busymark_video_player_host_shutdown(self->video_player_host);
  busymark_audio_player_host_destroy(self->audio_player_host);
  self->audio_player_host = nullptr;
}

static void main_window_destroy_cb(GtkWidget* window, gpointer user_data) {
  auto* self = MY_APPLICATION(user_data);
  if (GTK_WIDGET(self->main_window) == window) {
    self->main_window = nullptr;
  }
  // GtkWidget::destroy runs these handlers before the GTK container tears
  // down its children. The render hosts still own their view and channels.
  shutdown_owned_media(self);
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window = GTK_WINDOW(hdy_application_window_new());
  gtk_application_add_window(GTK_APPLICATION(application), window);
  self->main_window = window;
  gtk_window_set_title(window, kApplicationDisplayName);
  gtk_widget_set_name(GTK_WIDGET(window), "busymark-window");
  g_autoptr(GdkPixbuf) application_icon = load_application_icon();
  if (application_icon != nullptr) {
    gtk_window_set_default_icon(application_icon);
    gtk_window_set_icon(window, application_icon);
  }
  G_GNUC_BEGIN_IGNORE_DEPRECATIONS
  gtk_window_set_wmclass(window, APPLICATION_ID, APPLICATION_ID);
  G_GNUC_END_IGNORE_DEPRECATIONS
  if (application_icon == nullptr) {
    gtk_window_set_icon_name(window, APPLICATION_ID);
  }

  gtk_window_set_default_size(window, 1280, 720);
  if (uses_legacy_yaru_window_shadow()) {
    self->native_surface_css_provider = gtk_css_provider_new();
    gtk_css_provider_load_from_data(self->native_surface_css_provider,
        kLegacyYaruWindowShadowCompatibilityCss, -1, nullptr);
    gtk_style_context_add_provider_for_screen(gtk_widget_get_screen(GTK_WIDGET(window)),
        GTK_STYLE_PROVIDER(self->native_surface_css_provider), GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  self->flutter_view = GTK_WIDGET(view);
  GdkRGBA background_color;
  gdk_rgba_parse(&background_color, "#00000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));

  self->flutter_overlay = gtk_overlay_new();
  gtk_widget_set_hexpand(self->flutter_overlay, TRUE);
  gtk_widget_set_vexpand(self->flutter_overlay, TRUE);
  gtk_container_add(GTK_CONTAINER(self->flutter_overlay), GTK_WIDGET(view));
  busystack_git_flutter_plugin_set_accessibility_host(
      view, GTK_OVERLAY(self->flutter_overlay));
  gtk_widget_show(self->flutter_overlay);
  gtk_container_add(GTK_CONTAINER(window), self->flutter_overlay);

  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  // Register before realizing the view starts Dart execution.
  self->gtk_accent_host = busymark_gtk_accent_host_new(view, GTK_WIDGET(window));
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));
  self->chrome_host = busymark_linux_chrome_host_new(view, window, set_gtk_theme_preference);
  self->native_menu_channel = busymark_native_menu_channel_new(view);
  self->writerside_dialog_channel =
      busymark_writerside_dialog_channel_new(view, window);
  self->save_chooser_channel = busymark_save_chooser_channel_new(view, window);
  self->asset_input_channel = busymark_asset_input_channel_new(view);
  self->rich_clipboard_channel = busymark_rich_clipboard_channel_new(view);
  self->secure_credential_channel =
      busymark_secure_credential_channel_new(view);
  self->visualization_host =
      busymark_web_render_host_new(GTK_APPLICATION(self), window);
  busymark_web_render_host_register_channel(self->visualization_host, view);
  self->video_player_host =
      busymark_video_player_host_new(self->flutter_overlay);
  busymark_video_player_host_register_channel(self->video_player_host, view);
  self->audio_player_host = busymark_audio_player_host_new(view);
  g_signal_connect(window, "destroy", G_CALLBACK(main_window_destroy_cb), self);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
  hdy_init();

}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  auto* self = MY_APPLICATION(application);
  if (self->main_window != nullptr) {
    // SystemNavigator.pop detaches the window from GtkApplication before
    // quitting. Destroy it here so FlView releases its engine before exit.
    gtk_widget_destroy(GTK_WIDGET(self->main_window));
  }
  shutdown_owned_media(self);
  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  shutdown_owned_media(self);
  busymark_linux_chrome_host_free(self->chrome_host);
  self->chrome_host = nullptr;
  busymark_gtk_accent_host_free(self->gtk_accent_host);
  self->gtk_accent_host = nullptr;
  if (self->native_surface_css_provider != nullptr) {
    GdkScreen* screen = gdk_screen_get_default();
    if (screen != nullptr) gtk_style_context_remove_provider_for_screen(screen, GTK_STYLE_PROVIDER(self->native_surface_css_provider));
  }
  g_clear_object(&self->native_surface_css_provider);
  g_clear_object(&self->native_menu_channel);
  g_clear_object(&self->writerside_dialog_channel);
  g_clear_object(&self->save_chooser_channel);
  g_clear_object(&self->asset_input_channel);
  g_clear_object(&self->rich_clipboard_channel);
  g_clear_object(&self->secure_credential_channel);
  g_clear_object(&self->visualization_host);
  g_clear_object(&self->video_player_host);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}
static void my_application_init(MyApplication*) {}

MyApplication* my_application_new() {
  g_set_prgname(APPLICATION_ID);
  g_set_application_name(kApplicationDisplayName);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
