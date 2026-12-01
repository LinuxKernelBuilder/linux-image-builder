# linux-image-builder

验证 XXTX 的内核发行签名及包摘要，把内核、模块和 RootFS 写入 ext4 镜像。

在有足够临时磁盘空间的 Ubuntu amd64 上运行 `sudo ./run.sh ROOT IMAGE.ext4`。生成 ext4 和同路径 .vmlinuz；裸 ext4 供 QEMU 直接引导，未安装分区表或引导加载器。固定内核生产者、标签、签名公钥及包 SHA-256。

## 验证

使用 Ubuntu 24.04。运行 `./test.sh` 执行与 PR 相同的验收。查看 Actions 工件 evidence 获取本次日志、摘要或原始测量结果。

项目原创脚本采用 MIT 许可证。外部软件及被处理的文件保留其上游许可证。

.initrd.gz 是用于验收的启动探针。它加载同一内核包的 VirtIO 模块，只读挂载 /dev/vda，在磁盘用户空间中执行 shell、读取发行信息并向串口输出本次启动令牌。
