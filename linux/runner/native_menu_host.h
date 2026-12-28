#ifndef RUNNER_NATIVE_MENU_HOST_H_
#define RUNNER_NATIVE_MENU_HOST_H_

#include <flutter_linux/flutter_linux.h>

// The application owns the returned channel.
FlMethodChannel* busymark_native_menu_channel_new(FlView* view);

#endif  // RUNNER_NATIVE_MENU_HOST_H_
