#ifndef RUNNER_ASSET_INPUT_HOST_H_
#define RUNNER_ASSET_INPUT_HOST_H_

#include <flutter_linux/flutter_linux.h>

// The application owns the returned channel.
FlMethodChannel* busymark_asset_input_channel_new(FlView* view);

#endif  // RUNNER_ASSET_INPUT_HOST_H_
