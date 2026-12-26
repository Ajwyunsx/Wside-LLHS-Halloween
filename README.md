# Wside LLH'S Halloween

Wside 游戏源码，基于 [Lunar's Advanced Psych Fork](https://github.com/lunarcleint/Psych-Advanced-Hscript) 的 `c1ae1d6`。Wside 编程由 Ajwwk 负责。

- `source/` 包含引擎、菜单、触控和游戏逻辑。
- `assets/preload/` 与 `assets/scripts/` 包含可编辑的关卡和事件脚本。
- `assets/` 包含菜单与角色图像、应用图标、谱面、歌曲说明和独立音效。
- `Project.xml` 配置 Windows x64 与 Android ARM64 构建。

## 构建

运行前，将自己有权使用的菜单和场景音乐放回 `assets/preload/music/`、`assets/shared/music/`，并在 `assets/songs/<歌曲目录>/` 中补齐 `Inst` 和 `Voices` 音轨。原版的游戏结束提示音和声音测试文件位于 `assets/shared/sounds/`。部分界面使用 `assets/fonts/` 下的 `zhcn.otf`、`liber.ttf` 和 `liberbold.ttf`，可在本地构建时补齐。

项目使用 Haxe 4.3.7、Lime 8.2.2、OpenFL 9.2.2、HaxeFlixel 5.2.2 和 HScript 2.6.0。其余 Haxelib 依赖见 `Project.xml`。Windows 需要 Visual Studio C++ 工具链和 hxVLC 1.9.1。Android 使用 JDK 17、Android SDK 36、NDK r27、Gradle 8.13 和 Android Gradle Plugin 8.11.1。Android 的 Lime 构建模板需要将 `compileSdkVersion` 配为 36。

```sh
haxelib run lime build windows -64
haxelib run lime build android
```

发布构建会把 HScript 打包进可执行文件。开发时可加 `-D plain_hscript` 以便直接编辑输出目录中的脚本。

## 许可证

引擎衍生代码沿用 [Apache License 2.0](LICENSE)。Haxe-crypto 的许可证见 [haxe-crypto-LICENSE.txt](assets/compileData/haxe-crypto-LICENSE.txt)。

游戏素材保留原作者的权利和许可。仓库附带的字体来自 [Max 的 Pixel Arial 11](https://www.dafont.com/pixel-arial-11.font) 和 [Riciery Leal 的 VCR OSD Mono](https://www.dafont.com/vcr-osd-mono.font)。
