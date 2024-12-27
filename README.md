<div align="center">
<h1>md5-cj</h1>
</div>


<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.0.1-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.53.4-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-0.0%25-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/state-孵化/毕业-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/domain-HOS/Cloud-brightgreen" style="display: inline-block;" />
</p>

## 介绍

本库是用仓颉语言实现的MD5哈希函数，支持UTF-8编码。

### 项目特性

- 支持字符串输入的MD5哈希计算

- 支持增量更新，可以分多次输入数据

- 支持多种输出格式：十六进制字符串、字节数组、ArrayBuffer

### 源码目录

```shell
.
├── src
│   └── md5.cj
└── test
    └── md5_test.cj
```

### 接口说明



主要核心类和方法说明:

- `Md5` - MD5哈希计算的主类
  - `update(message: String)` - 更新要计算哈希值的消息
  - `hex()` - 返回十六进制格式的哈希值
  - `arrayBuffer()` - 返回ArrayBuffer格式的哈希值
  - `digest()` - 返回字节数组格式的哈希值
  - `array()` - 返回字节数组格式的哈希值(digest的别名)


## 使用说明
### 编译构建

描述具体的编译过程：

```shell
cpm update
cpm build
```

### 功能示例
功能示例描述:

示例代码如下：

```cangjie
main() {
    let md5 = Md5(true)
    md5.update("Hi There")
    println(md5.hex())
    println(md5.digest())
    println(md5.arrayBuffer())
}
```

执行结果如下：

```shell
xxx
```

## 约束与限制
在下述版本验证通过：

```
Cangjie Version: 0.57.3
```

## 开源协议
[MIT License](https://gitcode.com/Cangjie-TPC/md5-cj/blob/develop/LICENSE)

## 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。