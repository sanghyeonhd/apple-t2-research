# A12 Bypass - Modern C++20 Edition

iOS A12+ Activation Lock Bypass Tool implemented in professional, idiomatic modern C++20 with native libimobiledevice integration.

## Features

- **Modern C++20** - Concepts, ranges, `std::source_location`, strong types
- **Type-Safe Error Handling** - Custom `Result<T>` type similar to `std::expected`
- **RAII Throughout** - Automatic resource management for all C library handles
- **Thread-Safe Logging** - Source location aware, colored output
- **Clean Architecture** - Separation of concerns, dependency injection ready
- **Native Integration** - Direct libimobiledevice linking, no subprocess calls
- **Self-Contained** - All payload generation done locally

## Requirements

### Build Dependencies

```bash
# macOS (Homebrew)
brew install cmake pkg-config libimobiledevice libplist libzip sqlite3

# The libimobiledevice suite includes:
# - libimobiledevice
# - libusbmuxd  
# - libplist
# - libimobiledevice-glue
```

### Compiler Requirements

- C++20 compatible compiler (Clang 14+, GCC 11+, MSVC 2022+)
- CMake 3.20 or newer

## Building

```bash
cd cpp
mkdir build && cd build
cmake ..
make -j$(nproc)
```

### Build Options

```bash
# Debug build with symbols
cmake -DCMAKE_BUILD_TYPE=Debug ..

# Release build with optimizations
cmake -DCMAKE_BUILD_TYPE=Release ..
```

## Usage

```bash
# Interactive mode (prompts for GUID input method)
./a12_bypass

# Auto mode (auto-detect GUID via syslog)
./a12_bypass --auto

# Use preset GUID
./a12_bypass --guid 2A22A82B-C342-444D-972F-5270FB5080DF

# Verbose output
./a12_bypass -v --auto

# List supported devices
./a12_bypass --list

# Show version
./a12_bypass --version
```

## Command Line Options

| Option | Description |
|--------|-------------|
| `-a, --auto` | Auto mode: skip prompts, auto-detect GUID |
| `-g, --guid GUID` | Use preset GUID, skip detection |
| `-v, --verbose` | Enable verbose/debug logging |
| `-l, --list` | List all supported device models |
| `-h, --help` | Show help message |
| `--version` | Show version information |

## Project Structure

```
cpp/
├── CMakeLists.txt                          # Modern CMake configuration
├── include/a12bypass/
│   ├── core/
│   │   ├── types.hpp                       # Core types, strong types, constants
│   │   ├── result.hpp                      # Result<T> error handling
│   │   ├── error.hpp                       # Error codes and Error class
│   │   ├── logger.hpp                      # Thread-safe logging
│   │   └── raii.hpp                        # RAII wrappers for C handles
│   ├── device/
│   │   ├── device_manager.hpp              # Device detection/connection
│   │   ├── afc_client.hpp                  # Apple File Conduit client
│   │   ├── diagnostics_client.hpp          # Device control (reboot, etc.)
│   │   └── syslog_client.hpp               # Syslog relay client
│   ├── payload/
│   │   ├── sqlite_builder.hpp              # SQLite database generation
│   │   ├── epub_builder.hpp                # EPUB/ZIP creation
│   │   └── payload_generator.hpp           # Payload orchestration
│   ├── utils/
│   │   ├── guid_extractor.hpp              # GUID extraction utilities
│   │   └── plist_utils.hpp                 # Property list utilities
│   └── bypass/
│       ├── config.hpp                      # Configuration and constants
│       └── bypass_controller.hpp           # Main bypass orchestrator
├── src/
│   ├── main.cpp                            # CLI entry point
│   ├── core/
│   ├── device/
│   ├── payload/
│   ├── utils/
│   └── bypass/
└── resources/
    └── plists/                             # Device-specific MobileGestalt plists
```

## Modern C++ Features Used

### Error Handling with Result<T>

```cpp
Result<DeviceInfo> detect_device() {
    auto result = device_manager.connect();
    if (!result) {
        return Result<DeviceInfo>::failure(result.error());
    }
    return Result<DeviceInfo>::success(device_info);
}

// Usage with monadic operations
auto device = detect_device()
    .map([](auto& info) { return info.product_type; })
    .value_or(ProductType{"Unknown"});
```

### Strong Types

```cpp
using Udid = StrongType<std::string, UdidTag>;
using Guid = StrongType<std::string, GuidTag>;
using ProductType = StrongType<std::string, ProductTypeTag>;

// Prevents accidental mixing of similar types
void connect(const Udid& udid);  // Can't accidentally pass a Guid
```

### RAII Wrappers

```cpp
// Automatic cleanup of C library handles
using DeviceHandle = Handle<idevice_t, idevice_free>;
using AfcHandle = Handle<afc_client_t, afc_client_free>;

// All resources automatically cleaned up on scope exit
{
    DeviceHandle device{raw_device};
    // ... use device ...
}  // Automatically freed here
```

### Source Location Logging

```cpp
// Errors include source location automatically
Error::invalid_guid("bad-guid");  // Captures file:line:function

// Logging with automatic source location
LOG_INFO("Connected to ", device.name);  // Includes caller location
```

## How It Works

1. **Device Detection** - Connects via libimobiledevice to identify device model
2. **GUID Extraction** - Reboots device and collects syslogs to find SystemGroup GUID
3. **Payload Generation**:
   - Builds EPUB containing device-specific MobileGestalt plist
   - Creates BLDatabaseManager.sqlite with path traversal
   - Creates downloads.28.sqlitedb to trigger the chain
4. **Payload Deployment** - Uploads to device via AFC protocol
5. **Multi-Stage Reboot** - Triggers itunesstored → bookassetd chain
6. **Result** - MobileGestalt cache is overwritten

## Supported Devices

A12+ devices (iPhone XS and newer). Run `./a12_bypass --list` to see all supported models.

## Troubleshooting

### "Device not found"
- Ensure device is connected and trusted
- Try `idevice_id -l` to verify detection
- Check USB cable and port

### "Failed to start lockdown service"
- Device may need to be re-trusted
- Try disconnecting and reconnecting

### "GUID extraction failed"
- Ensure device can complete boot cycle
- Try manual GUID input mode
- Increase syslog timeout

### Build errors about missing headers
```bash
# Verify pkg-config can find libraries
pkg-config --cflags libimobiledevice-1.0
pkg-config --libs libimobiledevice-1.0
```

## License

For educational and research purposes only.

## Credits

- Original Python implementation authors
- libimobiledevice project
