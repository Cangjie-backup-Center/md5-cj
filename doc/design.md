# MD5 加密库设计文档

## 描述
MD5库提供了一个纯CangJie语言实现的MD5消息摘要算法。该库支持增量更新、UTF-8编码处理，并提供多种输出格式。实现遵循RFC 1321标准，可用于数据完整性校验和密码加密等场景。

## class Md5 设计 API

### 类描述
Md5类实现了标准的MD5消息摘要算法。它使用内部状态维护哈希计算过程，支持增量更新，并在完成计算后提供多种格式的输出选项。该实现特别注意了对UTF-8编码字符串的正确处理。

### 类API
```cangjie
public class Md5 {
    // 构造函数
    public init(sharedMemory: Bool)

    // 核心方法
    public func update(message: String): Md5
    public func finalize(): Unit
    
    // 输出方法
    public func hex(): String
    public func toString(): String
    public func digest(): Array<Byte>
    public func array(): Array<Byte>
    public func arrayBuffer(): Array<Byte>
}
```

## 架构图

### 依赖关系

```
+----------------+     
|     Client     |     
+----------------+     
        |
        | 使用
        v
+----------------+     使用     +------------------+
|      Md5       |------------>|  标准库组件       |
+----------------+             +------------------+
        |                      | - std.collection |
        |                      | - std.convert    |
        |                      | - std.math       |
        |                      | - std.io         |
+----------------+             | - encoding.hex   |
|   内部状态      |             | - std.format     |
| - blocks       |             +------------------+
| - h0,h1,h2,h3  |
| - bytes        |
| - finalized    |
+----------------+
```

### 架构设计说明
```
1. 单一职责设计
   - Md5类专注于MD5算法的实现
   - 通过内部状态管理哈希计算过程
   - 清晰分离数据输入和结果输出接口

2. 增量更新机制
   - 使用blocks数组存储中间计算状态
   - 支持分批处理大量数据
   - 自动管理UTF-8编码转换

3. 内存管理
   - 提供共享内存选项(sharedMemory参数)
   - 优化大数据处理的内存使用

4. 输出格式支持
   - hex/toString: 返回标准的32字符十六进制字符串
   - digest/array: 返回16字节的原始数据
   - arrayBuffer: 提供ArrayBuffer格式输出
```

## 使用示例

```cangjie
// 基本使用示例
import md5.*

main() {
    let md5 = Md5(true)
    md5.update("Hello World")
    println(md5.hex())  // b10a8db164e0754105b7a99be72e3fe5
}
```

```cangjie
// 增量更新示例
import md5.*

main() {
    let md5 = Md5(true)
    // 支持链式调用
    md5.update("The quick ")
       .update("brown fox ")
       .update("jumps over ")
       .update("the lazy dog")
    
    // 支持多种输出格式
    println(md5.hex())         // 十六进制字符串
    println(md5.digest())      // 字节数组
    println(md5.arrayBuffer()) // ArrayBuffer格式
}
```