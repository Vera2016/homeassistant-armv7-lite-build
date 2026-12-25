homeassistant-armv7-lite-build

面向 32 位 linux/arm/v7 设备（如玩客云 Armbian）的 Home Assistant 轻量交叉编译配置与脚本，基于 python:3.14-alpine 构建。

保留与编译的模块

• 全部官方内置组件目录：保留 homeassistant/components/ 下所有组件目录与 manifest.json，后台搜索和添加集成时结构完整。
• 核心运行依赖：安装 requirements.txt 过滤后的基础依赖，并安装 home-assistant/core 本体（--no-build-isolation --no-deps .）。
• 小米生态：python-miio、micloud（配合自定义集成 xiaomi_miot、xiaomi_home 使用）。
• 本地智能家居协议：paho-mqtt、aioesphomeapi、bleak-esphome、esphome-dashboard-api、noiseprotocol、chacha20poly1305-reuseable、matter-python-client、matter-ble-proxy。
• 音视频与网络基础：Python 包 av、wakeonlan、netifaces、pycryptodome、protobuf、pydantic、pydantic-core，以及 Alpine 系统包 libffi、openssl、zlib、libjpeg-turbo、libturbojpeg、ffmpeg、libstdc++、tzdata、iputils。
• 兼容占位模块：
	• hassio（由 hassio_stub.py 提供 AddonError、HassioNotReadyError、AddonState 等占位符号，避免 voice_support、analytics、mobile_app 等组件导入报错）。
	• pymicro_vad 与 pyspeex_noise（纯 Python 占位模块，并清空 cloud 与 assist_pipeline 的 manifest.json 中 requirements 字段，防止运行期触发 C++/Rust 源码编译）。
• 运行期按需补装依赖：启动命令为 hass -c /config，不加 --skip-pip，后续安装纯 Python 第三方集成时会自动补装到 /config/deps。

删除与排除的内容

• Supervisor 服务端与依赖：移除官方 homeassistant/components/hassio 实现，过滤 aiohasupervisor 与 supervisor。
• 重型云厂商、AI、投屏与语音依赖：从 requirements.txt 中过滤 openai、boto3、botocore、s3transfer、grpcio、pychromecast、pymicro-vad、pyspeex-noise。
• 未预装的冷门品牌 SDK：不再批量安装 requirements_all.txt 中的冷门硬件/云服务 SDK、大型科学计算库与多余面板前端资源。
• 非中英文语言与区域数据：
	• 删除 homeassistant 下除 en.json、zh-Hans.json、zh-Hant.json 外的 translations/*.json。
	• 删除 hass_frontend/translations/ 与 hass_frontend/static/translations/ 下除英文和简繁中文外的翻译文件。
	• 删除 babel/locale-data/ 下除 root.dat、en*.dat、zh*.dat 外的区域数据文件。
• 调试、测试与冗余文件：删除 tests、test、testing 目录以及 hass_frontend 下的 .map 文件；对 /opt/venv/lib 执行 compileall -b 生成平铺 .pyc，删除非 homeassistant 目录下的 .py 源码及 __pycache__，并对 .so* 动态库执行 strip --strip-unneeded。

编译步骤

编译前请先准备好 home-assistant/core 源码目录（以下示例假设位于 ~/ha-core），并确保 Docker Buildx 已启用 linux/arm/v7 跨架构构建支持。

方式一：使用 build.sh 编译

1. 赋予脚本执行权限并运行默认编译（默认读取 ~/ha-core，镜像标签 homeassistant-armv7-lite:latest，导出至 ~/homeassistant-armv7-lite.tar.gz）：
bash
chmod +x build.sh
./build.sh
请谨慎使用此类代码。
2. 如需自定义源码目录、镜像标签、导出路径或跳过导出，可通过环境变量覆盖：
bash
HA_CORE_DIR=/path/to/ha-core \
IMAGE_TAG=homeassistant-armv7-lite:latest \
EXPORT_TAR=$HOME/homeassistant-armv7-lite.tar.gz \
PULL_BASE=false \
./build.sh
请谨慎使用此类代码。
若只想构建到本地 Docker 而暂不导出压缩包，可追加 SKIP_EXPORT=1。

方式二：不使用 build.sh 手动编译

1. 将本仓库的 Dockerfile.homeassistant-armv7-lite 与 hassio_stub.py 复制到 home-assistant/core 源码根目录：
bash
cp Dockerfile.homeassistant-armv7-lite hassio_stub.py ~/ha-core/
请谨慎使用此类代码。
2. 进入源码目录，调用 docker buildx build 构建 linux/arm/v7 镜像：
bash
cd ~/ha-core
docker buildx build \
  --platform linux/arm/v7 \
  --pull=false \
  --progress=plain \
  -f Dockerfile.homeassistant-armv7-lite \
  -t homeassistant-armv7-lite:latest \
  --load .
请谨慎使用此类代码。
3. 导出镜像压缩包（用于传输到目标设备）：
bash
docker save homeassistant-armv7-lite:latest | gzip -1 > ~/homeassistant-armv7-lite.tar.gz
ls -lh ~/homeassistant-armv7-lite.tar.gz
请谨慎使用此类代码。

目标设备导入与启动

将 homeassistant-armv7-lite.tar.gz 传到玩客云后导入并启动容器（请将 /opt/ha-config 替换为实际配置目录）：
bash
gunzip -c homeassistant-armv7-lite.tar.gz | docker load
docker rm -f homeassistant 2>/dev/null || true
docker run -d --name homeassistant \
  --restart=unless-stopped \
  --network=host \
  -e TZ=Asia/Shanghai \
  -v /opt/ha-config:/config \
  homeassistant-armv7-lite:latest
请谨慎使用此类代码。
