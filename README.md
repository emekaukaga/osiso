# ọsịsọ — Historical build archive

This branch preserves the recovered pre-GitHub macOS builds (December 17–18, 2026) of ọsịsọ, previously named Speed Reader. The latest maintained application remains on [main](https://github.com/emekaukaga/osiso/tree/main); the existing [v0.2.4 GitHub release](https://github.com/emekaukaga/osiso/releases/tag/v0.2.4) is unchanged.

Each historical commit reproduces the extracted original build, preserving the native source, filenames, executable modes, resources and documentation from the corresponding archive. Common enclosing ZIP folders were removed to make the source browsable. Where two packages share a version number, both are retained. The initial preview includes the original DMG.

Original ZIPs and DMG are preserved byte-for-byte in `release-assets/`. These were development builds, not newly tested or notarized distributions; use the current release for normal installation.

## Build history

Dates below are the recorded archive-save times, not newly invented historical Git commit timestamps. The commits were created during retrospective import. The sequence follows build evolution; files saved a few seconds apart may be listed in a different order from the save timestamps.

| Build | Archive saved (UTC) | Original installer | Source snapshot |
| --- | --- | --- | --- |
| v0.1.0-preview | 2026-12-17 15:56:59 UTC | [Speed Reader - ZIP fallback.zip](release-assets/Speed%20Reader%20-%20ZIP%20fallback.zip) | [660d83f](https://github.com/emekaukaga/osiso/tree/660d83f87ccd23c302fb23d8ee7c36e46a38891d) |
| v0.1.1 | 2026-12-17 16:27:38 UTC | [Speed Reader 0.1.1 - Mac Repair.zip](release-assets/Speed%20Reader%200.1.1%20-%20Mac%20Repair.zip) | [5b151d5](https://github.com/emekaukaga/osiso/tree/5b151d5bebce0cd2e49462f919915dab1cf0c2f0) |
| v0.1.2-update | 2026-12-17 16:40:55 UTC | [Speed Reader 0.1.2 - Update.zip](release-assets/Speed%20Reader%200.1.2%20-%20Update.zip) | [72c25e2](https://github.com/emekaukaga/osiso/tree/72c25e2b01c86ad9ced29c7708216f2390198b3c) |
| v0.1.2-documented | 2026-12-17 16:42:50 UTC | [Speed Reader 0.1.2 - Documented Build.zip](release-assets/Speed%20Reader%200.1.2%20-%20Documented%20Build.zip) | [fbc28cf](https://github.com/emekaukaga/osiso/tree/fbc28cf5b784022945818ee0cbca8f4d7616d38c) |
| v0.2.0-speed-reader | 2026-12-17 17:00:28 UTC | [Speed Reader 0.2.0 - Mac Update.zip](release-assets/Speed%20Reader%200.2.0%20-%20Mac%20Update.zip) | [0c1dd30](https://github.com/emekaukaga/osiso/tree/0c1dd308bb156a5c89473394900ef05e09a8a34a) |
| v0.2.0-osiso | 2026-12-17 16:59:38 UTC | [osiso-0.2.0-Mac.zip](release-assets/osiso-0.2.0-Mac.zip) | [be402b8](https://github.com/emekaukaga/osiso/tree/be402b86523befee46aa90e88ef06babcb1ab2e4) |
| v0.2.1 | 2026-12-17 17:02:34 UTC | [osiso-0.2.1-Mac.zip](release-assets/osiso-0.2.1-Mac.zip) | [3af0cb4](https://github.com/emekaukaga/osiso/tree/3af0cb449bdde3c560a03fdd91a2bef76bb2eb77) |
| v0.2.2 | 2026-12-17 22:23:24 UTC | [osiso-0.2.2-Mac.zip](release-assets/osiso-0.2.2-Mac.zip) | [1c5e8eb](https://github.com/emekaukaga/osiso/tree/1c5e8eb46e7ad18251e481a8aa14d670f7d8912e) |
| v0.2.3 | 2026-12-17 22:27:59 UTC | [osiso-0.2.3-Mac.zip](release-assets/osiso-0.2.3-Mac.zip) | [dd8c2d2](https://github.com/emekaukaga/osiso/tree/dd8c2d204da37527cb22e15f334ae6be81b104b9) |
| v0.2.4-original | 2026-12-18 14:42:00 UTC | [osiso-0.2.4-Mac.zip](release-assets/osiso-0.2.4-Mac.zip) | [819958b](https://github.com/emekaukaga/osiso/tree/819958bbb70a7e9b8e316dbe832fe2d992654b12) |

Original v0.1.0 disk image: [Speed Reader.dmg](release-assets/Speed%20Reader.dmg).

## Archive checksums (SHA-256)

```text
3a63acb83a20a4594ab0fcef1d71a811c6891efcef785b44859d733884e18c1f  Speed Reader - ZIP fallback.zip
20f6a727928729ccafea7cf78d3d84d981776c8a46545e92311a0eed408e45af  Speed Reader 0.1.1 - Mac Repair.zip
f3e0d1d1be18eb20d07251dc7a0ea497fff136902fad530b37e7f5b090b7743a  Speed Reader 0.1.2 - Update.zip
dc151fa37f62cd4657015c9d83aa081887232217bedc9475875209e6136cc64f  Speed Reader 0.1.2 - Documented Build.zip
084b4653a9c1b4e93b0d9345b764e9ea872e0086527b45c244214b747fbf329a  Speed Reader 0.2.0 - Mac Update.zip
e33ce230b2a5bd9000f335d397c6a476394cbc72019870bd365a5b50481cfc04  osiso-0.2.0-Mac.zip
8930f76d462b5f0073eff37f45076252bf38d158fb928f91f42cd6c515dc1130  osiso-0.2.1-Mac.zip
6a80e6bce8b68a04fd858c5a46ad80560045d768b0834ae2b0268408990e13b9  osiso-0.2.2-Mac.zip
5aac0f1af53118a2208ad3bb3fbcbc3db71dc88f3120d5450280ea77541bd407  osiso-0.2.3-Mac.zip
7b0c2eabd6b2be525b2acd09b7b65547247750c9cfa5b1f7c503847ef5e050b7  osiso-0.2.4-Mac.zip
```

© 2026 CKU. All rights reserved.
