#include "asset_input_host.h"

#include <algorithm>
#include <cstring>
#include <gdk-pixbuf/gdk-pixbuf.h>

constexpr char kAssetInputChannel[] = "com.busymark.app/asset_input";

static FlValue* local_paths_from_uris(gchar** uris) {
  FlValue* paths = fl_value_new_list();
  if (uris == nullptr) {
    return paths;
  }
  for (gchar** current = uris; *current != nullptr; current++) {
    g_autoptr(GError) error = nullptr;
    g_autofree gchar* path = g_filename_from_uri(*current, nullptr, &error);
    if (path != nullptr) {
      fl_value_append_take(paths, fl_value_new_string(path));
    }
  }
  return paths;
}

static void clipboard_audio_received(GtkClipboard*,
                                     GtkSelectionData* selection,
                                     gpointer user_data) {
  g_autoptr(FlMethodCall) call = FL_METHOD_CALL(user_data);
  // Keep the platform message within the shared asset limit in Dart.
  constexpr gint kMaximumAudioBytes = 100 * 1024 * 1024;
  const guchar* data = gtk_selection_data_get_data(selection);
  const gint length = gtk_selection_data_get_length(selection);
  g_autoptr(FlValue) result = nullptr;
  if (data != nullptr && length > 0 && length <= kMaximumAudioBytes &&
      gtk_selection_data_get_format(selection) == 8) {
    result = fl_value_new_uint8_list(data, static_cast<size_t>(length));
  }
  fl_method_call_respond_success(call, result, nullptr);
}

static void clipboard_audio_targets_received(GtkClipboard* clipboard,
                                             GdkAtom* targets,
                                             gint count,
                                             gpointer user_data) {
  g_autoptr(FlMethodCall) call = FL_METHOD_CALL(user_data);
  // Request only byte representations for supported audio containers. URI
  // lists and image targets remain on their existing clipboard paths.
  constexpr const char* kMimeTypes[] = {
      "audio/wav",   "audio/x-wav",  "audio/wave",   "audio/vnd.wave",
      "audio/mpeg",  "audio/mp3",    "audio/x-mp3",  "audio/ogg",
      "audio/opus",  "audio/flac",   "audio/x-flac", "audio/aac",
      "audio/x-aac", "audio/mp4",   "audio/m4a",    "audio/x-m4a",
      "audio/webm",
  };
  if (targets != nullptr && count > 0) {
    for (const auto* mime_type : kMimeTypes) {
      const GdkAtom target = gdk_atom_intern_static_string(mime_type);
      if (std::find(targets, targets + count, target) != targets + count) {
        gtk_clipboard_request_contents(clipboard, target,
                                       clipboard_audio_received,
                                       g_steal_pointer(&call));
        return;
      }
    }
  }
  fl_method_call_respond_success(call, nullptr, nullptr);
}

static void asset_input_method_call_cb(FlMethodChannel*,
                                       FlMethodCall* method_call,
                                       gpointer) {
  const gchar* method = fl_method_call_get_name(method_call);
  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  if (strcmp(method, "readClipboardImageFiles") == 0) {
    g_auto(GStrv) uris = gtk_clipboard_wait_for_uris(clipboard);
    g_autoptr(FlValue) paths = local_paths_from_uris(uris);
    fl_method_call_respond_success(method_call, paths, nullptr);
    return;
  }
  if (strcmp(method, "readClipboardImagePng") == 0) {
    g_autoptr(GdkPixbuf) pixbuf = gtk_clipboard_wait_for_image(clipboard);
    if (pixbuf == nullptr) {
      g_autoptr(FlValue) result = fl_value_new_null();
      fl_method_call_respond_success(method_call, result, nullptr);
      return;
    }
    gchar* buffer = nullptr;
    gsize length = 0;
    g_autoptr(GError) error = nullptr;
    if (!gdk_pixbuf_save_to_buffer(pixbuf, &buffer, &length, "png", &error,
                                   nullptr)) {
      g_autoptr(FlValue) details = fl_value_new_null();
      fl_method_call_respond_error(
          method_call, "asset.clipboard-encode-failed",
          error != nullptr ? error->message : "Could not encode clipboard image.",
          details, nullptr);
      return;
    }
    g_autoptr(GBytes) bytes = g_bytes_new_take(buffer, length);
    g_autoptr(FlValue) result = fl_value_new_uint8_list_from_bytes(bytes);
    fl_method_call_respond_success(method_call, result, nullptr);
    return;
  }
  if (strcmp(method, "readClipboardAudio") == 0) {
    gtk_clipboard_request_targets(clipboard, clipboard_audio_targets_received,
                                  g_object_ref(method_call));
    return;
  }
  fl_method_call_respond_not_implemented(method_call, nullptr);
}

static void asset_drag_data_received_cb(GtkWidget*,
                                        GdkDragContext* context,
                                        gint,
                                        gint,
                                        GtkSelectionData* selection,
                                        guint,
                                        guint time,
                                        gpointer user_data) {
  auto* channel = FL_METHOD_CHANNEL(user_data);
  g_auto(GStrv) uris = gtk_selection_data_get_uris(selection);
  g_autoptr(FlValue) paths = local_paths_from_uris(uris);
  const gboolean accepted = fl_value_get_length(paths) > 0;
  if (accepted) {
    fl_method_channel_invoke_method(channel,
                                    "assetFilesDropped", paths, nullptr,
                                    nullptr, nullptr);
  }
  gtk_drag_finish(context, accepted, FALSE, time);
}

FlMethodChannel* busymark_asset_input_channel_new(FlView* view) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  FlMethodChannel* channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      kAssetInputChannel, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      channel, asset_input_method_call_cb, nullptr, nullptr);
  GtkTargetEntry targets[] = {
      {const_cast<gchar*>("text/uri-list"), 0, 0},
  };
  gtk_drag_dest_set(GTK_WIDGET(view), GTK_DEST_DEFAULT_ALL, targets, 1,
                    GDK_ACTION_COPY);
  // Disconnect when the channel is released, even if the view survives it.
  g_signal_connect_object(view, "drag-data-received",
                          G_CALLBACK(asset_drag_data_received_cb), channel,
                          static_cast<GConnectFlags>(0));
  return channel;
}
