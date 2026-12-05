#include "save_chooser_host.h"

#include <fcntl.h>
#include <sys/stat.h>

#include <cstring>
#include <string>

namespace {

constexpr char kActiveChooser[] = "busymark-active-file-chooser";

const gchar* string_arg(FlValue* args, const gchar* key) {
  FlValue* value = fl_value_lookup_string(args, key);
  return value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_STRING
             ? fl_value_get_string(value)
             : nullptr;
}

bool bool_arg(FlValue* args, const gchar* key) {
  FlValue* value = fl_value_lookup_string(args, key);
  return value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_BOOL &&
         fl_value_get_bool(value);
}

void set_string(FlValue* value, const char* key, const gchar* string) {
  fl_value_set_string_take(value, key, string == nullptr
                                          ? fl_value_new_null()
                                          : fl_value_new_string(string));
}

bool read_stamp(const gchar* path, int flags, struct statx& stamp) {
  constexpr unsigned int required = STATX_TYPE | STATX_MODE | STATX_INO |
                                    STATX_SIZE | STATX_MTIME | STATX_CTIME;
  return statx(AT_FDCWD, path, flags, required | STATX_BTIME, &stamp) == 0 &&
         (stamp.stx_mask & required) == required;
}

std::string timestamp(const struct statx_timestamp& time) {
  return std::to_string(time.tv_sec) + ":" + std::to_string(time.tv_nsec);
}

std::string identity(const struct statx& stamp) {
  std::string result = std::to_string(stamp.stx_dev_major) + ":" +
                       std::to_string(stamp.stx_dev_minor) + ":" +
                       std::to_string(static_cast<int64_t>(stamp.stx_ino));
  if (stamp.stx_mask & STATX_BTIME) result += ":" + timestamp(stamp.stx_btime);
  return result;
}

std::string version(const struct statx& stamp) {
  return identity(stamp) + "/" + std::to_string(stamp.stx_mode) + "/" +
         std::to_string(stamp.stx_size) + "/" + timestamp(stamp.stx_mtime) +
         "/" + timestamp(stamp.stx_ctime);
}

FlValue* selection(const gchar* path, bool replacing, bool allow_link) {
  g_autofree gchar* folder = g_path_get_dirname(path);
  struct statx parent;
  if (!g_utf8_validate(path, -1, nullptr) || !read_stamp(folder, 0, parent) ||
      !S_ISDIR(parent.stx_mode)) {
    return nullptr;
  }
  g_autoptr(FlValue) result = fl_value_new_map();
  set_string(result, "path", path);
  set_string(result, "parent", identity(parent).c_str());
  if (replacing) {
    struct statx entry;
    if (!read_stamp(path, AT_SYMLINK_NOFOLLOW, entry)) return nullptr;
    if (allow_link && S_ISLNK(entry.stx_mode)) {
      g_autofree gchar* target = g_file_read_link(path, nullptr);
      struct statx referent;
      if (target == nullptr || !g_utf8_validate(target, -1, nullptr) ||
          !read_stamp(path, 0, referent) ||
          !S_ISREG(referent.stx_mode)) {
        return nullptr;
      }
      set_string(result, "linkTarget", target);
      set_string(result, "referent", version(referent).c_str());
    } else if (!S_ISREG(entry.stx_mode)) {
      return nullptr;
    }
    set_string(result, "entry", version(entry).c_str());
  }
  return g_steal_pointer(&result);
}

struct FileChooser {
  FlMethodCall* call;
  GtkWindow* parent;
  FlValue* review = nullptr;
  std::string reviewed_path;
  std::string suffix;
  bool suffix_only_when_missing;
  bool allow_link;
  int max_width = 0;
  int max_height = 0;

  ~FileChooser() {
    if (parent != nullptr) {
      g_object_remove_weak_pointer(G_OBJECT(parent),
                                   reinterpret_cast<gpointer*>(&parent));
    }
    g_clear_pointer(&review, fl_value_unref);
    g_clear_object(&call);
  }
};

void finish(GtkWidget* dialog, FileChooser* state, FlValue* result,
            const gchar* error = nullptr) {
  g_autoptr(FlMethodCall) call = g_steal_pointer(&state->call);
  if (call == nullptr) return;
  // The overwrite result can be owned by the chooser. Keep it alive until
  // after the modal is retired and the parent's chooser slot is cleared.
  g_autoptr(FlValue) response = result == nullptr ? nullptr : fl_value_ref(result);
  gtk_widget_destroy(dialog);
  if (error != nullptr) {
    fl_method_call_respond_error(call, error, nullptr, nullptr, nullptr);
  } else {
    fl_method_call_respond_success(call, response, nullptr);
  }
}

void dialog_destroyed(GtkWidget* widget, gpointer data) {
  auto* state = static_cast<FileChooser*>(data);
  GtkWindow* parent = state->parent;
  if (parent != nullptr &&
      g_object_get_data(G_OBJECT(parent), kActiveChooser) == widget) {
    g_object_set_data(G_OBJECT(parent), kActiveChooser, nullptr);
  }
  g_autoptr(FlMethodCall) call = g_steal_pointer(&state->call);
  if (call != nullptr) {
    fl_method_call_respond_success(call, nullptr, nullptr);
  }
}

// Keep the amended name in the chooser. GTK then validates that pathname
// itself and prompts only if that exact destination exists.
bool amend_name(GtkFileChooser* chooser, const gchar* path,
                const FileChooser* state) {
  if (state->suffix.empty()) return false;
  g_autofree gchar* name = g_path_get_basename(path);
  const gchar* extension = strrchr(name, '.');
  if (extension != nullptr && extension != name &&
      (state->suffix_only_when_missing ||
       g_ascii_strcasecmp(extension, state->suffix.c_str()) == 0)) {
    return false;
  }
  g_autofree gchar* folder = g_path_get_dirname(path);
  g_autofree gchar* current = gtk_file_chooser_get_current_folder(chooser);
  if (g_strcmp0(folder, current) != 0) {
    gtk_file_chooser_set_current_folder(chooser, folder);
  }
  const std::string amended = std::string(name) + state->suffix;
  gtk_file_chooser_set_current_name(chooser, amended.c_str());
  return true;
}

bool confirm_replacement(GtkWindow* chooser, const gchar* path) {
  g_autofree gchar* file = g_filename_display_basename(path);
  g_autofree gchar* parent = g_path_get_dirname(path);
  g_autofree gchar* folder = g_filename_display_basename(parent);
  g_autoptr(GtkWidget) prompt = GTK_WIDGET(g_object_ref_sink(gtk_message_dialog_new(
      chooser, static_cast<GtkDialogFlags>(GTK_DIALOG_MODAL |
                                           GTK_DIALOG_DESTROY_WITH_PARENT),
      GTK_MESSAGE_QUESTION, GTK_BUTTONS_NONE,
      g_dgettext("gtk30", "A file named “%s” already exists.  Do you want to "
                          "replace it?"),
      file)));
  GtkDialog* dialog = GTK_DIALOG(prompt);
  gtk_message_dialog_format_secondary_text(
      GTK_MESSAGE_DIALOG(prompt),
      g_dgettext("gtk30", "The file already exists in “%s”.  Replacing it will "
                          "overwrite its contents."),
      folder);
  GtkWidget* cancel = gtk_dialog_add_button(
      dialog, g_dgettext("gtk30", "_Cancel"), GTK_RESPONSE_CANCEL);
  gtk_dialog_add_button(dialog, g_dgettext("gtk30", "_Replace"),
                        GTK_RESPONSE_ACCEPT);
  gtk_dialog_set_default_response(dialog, GTK_RESPONSE_CANCEL);
  gtk_widget_grab_focus(cancel);
  const int answer = gtk_dialog_run(dialog);
  gtk_widget_destroy(prompt);
  return answer == GTK_RESPONSE_ACCEPT;
}

GtkFileChooserConfirmation confirm_overwrite(GtkFileChooser* chooser,
                                              gpointer data) {
  auto* state = static_cast<FileChooser*>(data);
  if (state->call == nullptr) {
    return GTK_FILE_CHOOSER_CONFIRMATION_SELECT_AGAIN;
  }
  g_clear_pointer(&state->review, fl_value_unref);
  state->reviewed_path.clear();
  g_autofree gchar* path = gtk_file_chooser_get_filename(chooser);
  if (path == nullptr || amend_name(chooser, path, state)) {
    return GTK_FILE_CHOOSER_CONFIRMATION_SELECT_AGAIN;
  }
  // GTK's built-in prompt defaults to Replace and can be bypassed by a failed
  // folder metadata lookup. Require a positive response from the native dialog.
  g_autoptr(GtkWidget) parent = GTK_WIDGET(g_object_ref(chooser));
  g_autoptr(FlValue) review = selection(path, true, state->allow_link);
  if (!confirm_replacement(GTK_WINDOW(parent), path) || state->call == nullptr) {
    return GTK_FILE_CHOOSER_CONFIRMATION_SELECT_AGAIN;
  }
  state->reviewed_path = path;
  state->review = g_steal_pointer(&review);
  return GTK_FILE_CHOOSER_CONFIRMATION_ACCEPT_FILENAME;
}

void save_response(GtkDialog* dialog, gint response_id, gpointer data) {
  auto* state = static_cast<FileChooser*>(data);
  if (state->call == nullptr) return;
  GtkWidget* widget = GTK_WIDGET(dialog);
  if (response_id != GTK_RESPONSE_ACCEPT) {
    finish(widget, state, nullptr);
    return;
  }
  GtkFileChooser* chooser = GTK_FILE_CHOOSER(dialog);
  g_autofree gchar* path = gtk_file_chooser_get_filename(chooser);
  if (path == nullptr) {
    finish(widget, state, nullptr, "invalid-destination");
    return;
  }
  if (amend_name(chooser, path, state)) {
    g_clear_pointer(&state->review, fl_value_unref);
    state->reviewed_path.clear();
    return;
  }
  if (state->reviewed_path == path) {
    finish(widget, state, state->review,
           state->review == nullptr ? "invalid-destination" : nullptr);
    return;
  }
  g_autoptr(FlValue) result = selection(path, false, state->allow_link);
  finish(widget, state, result,
         result == nullptr ? "invalid-destination" : nullptr);
}

void open_response(GtkDialog* dialog, gint response_id, gpointer data) {
  auto* state = static_cast<FileChooser*>(data);
  if (state->call == nullptr) return;
  GtkWidget* widget = GTK_WIDGET(dialog);
  if (response_id != GTK_RESPONSE_ACCEPT) {
    finish(widget, state, nullptr);
    return;
  }
  g_autofree gchar* path =
      gtk_file_chooser_get_filename(GTK_FILE_CHOOSER(dialog));
  if (path == nullptr || !g_path_is_absolute(path) ||
      !g_utf8_validate(path, -1, nullptr) ||
      !g_file_test(path, G_FILE_TEST_IS_REGULAR)) {
    finish(widget, state, nullptr, "invalid-source");
    return;
  }
  g_autoptr(FlValue) result = fl_value_new_string(path);
  finish(widget, state, result);
}

void add_filter(GtkFileChooser* chooser, FlValue* args) {
  const auto* label = string_arg(args, "filterLabel");
  auto* patterns = fl_value_lookup_string(args, "patterns");
  if (label == nullptr || patterns == nullptr ||
      fl_value_get_type(patterns) != FL_VALUE_TYPE_LIST ||
      fl_value_get_length(patterns) == 0) {
    return;
  }
  GtkFileFilter* filter = gtk_file_filter_new();
  gtk_file_filter_set_name(filter, label);
  for (size_t index = 0; index < fl_value_get_length(patterns); ++index) {
    auto* value = fl_value_get_list_value(patterns, index);
    if (fl_value_get_type(value) == FL_VALUE_TYPE_STRING) {
      gtk_file_filter_add_pattern(filter, fl_value_get_string(value));
    }
  }
  gtk_file_chooser_add_filter(chooser, filter);
  GtkFileFilter* all_files = gtk_file_filter_new();
  gtk_file_filter_set_name(all_files, g_dgettext("gtk30", "All Files"));
  gtk_file_filter_add_pattern(all_files, "*");
  gtk_file_chooser_add_filter(chooser, all_files);
  gtk_file_chooser_set_filter(chooser, filter);
}

void fit_chooser_to_monitor(GtkWindow* dialog, FileChooser* state) {
  // The chooser's preferred size can exceed the current monitor work area.
  GtkWindow* parent = gtk_window_get_transient_for(dialog);
  if (parent == nullptr) return;
  GdkWindow* parent_surface = gtk_widget_get_window(GTK_WIDGET(parent));
  if (parent_surface == nullptr) return;
  GdkDisplay* display = gdk_window_get_display(parent_surface);
  GdkMonitor* monitor =
      gdk_display_get_monitor_at_window(display, parent_surface);
  if (monitor == nullptr) return;
  GdkRectangle workarea;
  gdk_monitor_get_workarea(monitor, &workarea);
  if (GdkWindow* surface = gtk_widget_get_window(GTK_WIDGET(dialog))) {
    // Server-side decorations appear outside the GTK client size on X11.
    GdkRectangle frame;
    gdk_window_get_frame_extents(surface, &frame);
    workarea.width -= MAX(0, frame.width - gdk_window_get_width(surface));
    workarea.height -= MAX(0, frame.height - gdk_window_get_height(surface));
  }
  if (workarea.width <= 0 || workarea.height <= 0 ||
      (workarea.width == state->max_width && workarea.height == state->max_height)) {
    return;
  }
  state->max_width = workarea.width;
  state->max_height = workarea.height;
  GdkGeometry hints = {};
  hints.max_width = workarea.width;
  hints.max_height = workarea.height;
  gtk_window_set_geometry_hints(dialog, nullptr, &hints, GDK_HINT_MAX_SIZE);
}

gboolean chooser_configured(GtkWidget* widget, GdkEventConfigure*, gpointer data) {
  fit_chooser_to_monitor(GTK_WINDOW(widget), static_cast<FileChooser*>(data));
  return GDK_EVENT_PROPAGATE;
}

void method_call(FlMethodChannel*, FlMethodCall* call, gpointer data) {
  const auto* method = fl_method_call_get_name(call);
  const bool saving = g_strcmp0(method, "save") == 0;
  if (!saving && g_strcmp0(method, "open") != 0) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  g_autoptr(GtkWindow) parent = GTK_WINDOW(g_weak_ref_get(static_cast<GWeakRef*>(data)));
  if (parent == nullptr || gtk_widget_in_destruction(GTK_WIDGET(parent)) ||
      g_object_get_data(G_OBJECT(parent), kActiveChooser) != nullptr) {
    fl_method_call_respond_success(call, nullptr, nullptr);
    return;
  }
  FlValue* args = fl_method_call_get_args(call);
  if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
    fl_method_call_respond_error(call, "invalid-arguments", nullptr, nullptr,
                                 nullptr);
    return;
  }
  const gchar* action = string_arg(args, "actionLabel");
  const gchar* accept = string_arg(args, "acceptLabel");
  const gchar* cancel = string_arg(args, "cancelLabel");
  const gchar* name = string_arg(args, "suggestedName");
  const gchar* suffix = string_arg(args, "suffix");
  if (action == nullptr || cancel == nullptr || (saving && name == nullptr)) {
    fl_method_call_respond_error(call, "invalid-arguments", nullptr, nullptr,
                                 nullptr);
    return;
  }
  GtkWidget* dialog = gtk_file_chooser_dialog_new(
      action, parent,
      saving ? GTK_FILE_CHOOSER_ACTION_SAVE : GTK_FILE_CHOOSER_ACTION_OPEN,
      cancel, GTK_RESPONSE_CANCEL, accept != nullptr ? accept : action,
      GTK_RESPONSE_ACCEPT, nullptr);
  auto* state = new FileChooser{
      FL_METHOD_CALL(g_object_ref(call)), parent, nullptr, {},
      suffix != nullptr ? suffix : "", bool_arg(args, "suffixOnlyWhenMissing"),
      bool_arg(args, "allowLink")};
  g_object_add_weak_pointer(G_OBJECT(parent),
                            reinterpret_cast<gpointer*>(&state->parent));
  g_object_set_data_full(G_OBJECT(dialog), "busymark-file-chooser", state,
                         [](gpointer state) {
                           delete static_cast<FileChooser*>(state);
                         });
  g_object_set_data(G_OBJECT(parent), kActiveChooser, dialog);
  gtk_window_set_modal(GTK_WINDOW(dialog), TRUE);
  gtk_window_set_destroy_with_parent(GTK_WINDOW(dialog), TRUE);
  fit_chooser_to_monitor(GTK_WINDOW(dialog), state);
  gtk_dialog_set_default_response(GTK_DIALOG(dialog), GTK_RESPONSE_ACCEPT);
  GtkFileChooser* chooser = GTK_FILE_CHOOSER(dialog);
  if (const gchar* folder = string_arg(args, "initialDirectory")) {
    gtk_file_chooser_set_current_folder(chooser, folder);
  }
  add_filter(chooser, args);
  if (saving) {
    gtk_file_chooser_set_do_overwrite_confirmation(chooser, TRUE);
    gtk_file_chooser_set_current_name(chooser, name);
    g_signal_connect(dialog, "confirm-overwrite", G_CALLBACK(confirm_overwrite),
                     state);
    g_signal_connect(dialog, "response", G_CALLBACK(save_response), state);
  } else {
    gtk_file_chooser_set_local_only(chooser, TRUE);
    g_signal_connect(dialog, "response", G_CALLBACK(open_response), state);
  }
  g_signal_connect(dialog, "destroy", G_CALLBACK(dialog_destroyed), state);
  g_signal_connect(dialog, "configure-event", G_CALLBACK(chooser_configured),
                   state);
  gtk_widget_show(dialog);
}

}  // namespace

FlMethodChannel* busymark_save_chooser_channel_new(FlView* view,
                                                  GtkWindow* parent) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  FlMethodChannel* channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "busymark/save_chooser", FL_METHOD_CODEC(codec));
  auto* parent_ref = new GWeakRef;
  g_weak_ref_init(parent_ref, G_OBJECT(parent));
  fl_method_channel_set_method_call_handler(
      channel, method_call, parent_ref, [](gpointer data) {
        auto* ref = static_cast<GWeakRef*>(data);
        g_weak_ref_clear(ref);
        delete ref;
      });
  return channel;
}
