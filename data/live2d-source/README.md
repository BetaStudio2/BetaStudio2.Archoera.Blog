# Live2D 原始模型

这里放的是未经压缩的 Live2D 源文件（moc3 / 4096 PNG 纹理 / physics / cdi），
**不会**进入发布产物，只有 `Desktop/public/live2d/model/` 下的优化结果会被部署。

发布用的 `model-bundle.js` 由脚本生成：

```bash
# 从本目录的原始文件重建（纹理降到 2048 WebP）
node scripts/optimize-live2d.mjs --from-originals

# 只把当前 bundle 里的纹理重新压一遍
node scripts/optimize-live2d.mjs --size=1024 --quality=82
```

压缩后纹理 12.4MB → 约 0.7MB，bundle 22.2MB → 约 6.6MB（gzip 3.3MB），
显存占用从约 178MB 降到约 45MB。需要更高画质时把 `--size` 调回 4096 再生成即可。