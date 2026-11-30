# AutorunNX2

An attempt at porting [Autorun](https://github.com/autorunhq/autorun) to Nintendo Switch 2.

This repository contains the V2 port at platform 09C. It is an experimental Windows compatibility runtime, not a working Windows game launcher yet.

## What works so far

- Single NRO build and native launcher on Switch 2; separate SD directory and resumable FTP transfer.
- Stock kaiHEN protocol 13 status query and six-core permission mask.
- Native JIT allocation, code publication, execution, republication and cleanup tests.
- Native Wine host metadata allocation, aligned data allocation (208 MiB tested), view bookkeeping, and real host VM initialization.
- Bounded guest storage with independent guest addresses, checked copies, permissions, overlap rejection and zeroed reuse.
- Diagnostic Wine NT memory APIs: reserve, commit, query, protect, read/write, decommit and release.
- Box64 interpreter mediated instruction fetch across independently backed guest pages, including rejection of an inaccessible immediate before register modification.

These milestones passed on hardware through 09C. They do not mean Windows programs can run yet.

## What's left

- 09D: mediate Box64 data operands and stack access, including invalid writes.
- Extend guest VM support beyond the bounded diagnostic backend and integrate Wine and CPU translators.
- Complete PE loading and execution, thread and exception handling, and general Windows application compatibility.
- Validate FEX and Box64 execution, graphics (OunceVK/DXVK), audio, input and performance with actual Windows programs.
- Investigate the cleanup stall seen after the 09C diagnostic.

## Building

Run BuildV2.bat on Windows with the Switch 2 libounce/devkitPro SDK, OunceVK, MSYS2, Python 3.11+, Git, CMake and make installed. Regular MSYS2 host GCC and PE build tools are needed for the shared Wine DLL build; set NX2_PE_BASH if MSYS2 is installed outside C:\msys64. The scripts fetch pinned upstream source and verified dependency bundles and build the required components. First build may require substantial downloads.

Output: `ReleaseV2/switch/AutorunV2/AutorunV2.nro`.

## Transferring to your Switch 2

You can copy the contents of `ReleaseV2/switch` to the `switch` folder on your SD card manually, or use the included FTP transfer script.

1. Connect your PC and Switch 2 to the same local network.
2. Start an FTP server on your Switch 2 that exposes the SD card.
3. Note the IP address and port shown by the FTP server. For example, if it shows IP `192.168.1.50` and port `1337`, your FTP endpoint is `ftp://192.168.1.50:1337`. These are example values; use your own console's address and server port.
4. After a successful build, double-click `TransferV2.bat`.
5. When asked for the FTP endpoint, type your own address in the format above and press Enter.

No source changes are required. To supply the address directly, open Command Prompt in the repository folder and run:

```bat
TransferV2.bat -Endpoint ftp://192.168.1.50:1337
```

Replace `192.168.1.50` and `1337` with your console's actual IP and FTP port. To remember your address for future double-click launches, you can optionally run this once in Command Prompt and then open a new terminal or restart Explorer/sign out and back in so it inherits the updated environment:

```bat
setx AUTORUNNX2_FTP "ftp://192.168.1.50:1337"
```

Use `-Preview` to list pending files without uploading, or `-Full` to resend all manifest files. The script verifies local file hashes and resumes incremental transfers for the same FTP endpoint. The destination on your SD card is `/switch/AutorunV2`. If you replace or erase your SD card, use `-Full` rather than relying on the previous transfer history.

Keep FTP on your trusted local network; the transfer script uses plain FTP, not encrypted FTP.

The checked-in V2 source is the working source tree; no V1 build or release directory is required. Generated binaries, caches and logs are excluded. This standalone build layout has not yet been tested end to end.

Upstream licenses apply. No commercial game files are included.