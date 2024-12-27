# MD5 API 文档

## 类 Md5

### 构造函数

```cangjie
/*
* 创建一个新的MD5实例
* 参数sharedMemory-是否使用共享内存模式
* 返回新创建的MD5实例
*/
public init(sharedMemory: Bool)
```

### 方法

```cangjie
/*
* 更新MD5哈希计算的输入数据
* 可以多次调用该方法来分批处理大量数据
* 参数message-要计算哈希值的输入字符串
* 返回当前MD5实例(支持链式调用)
* 如果已经调用过finalize()，将抛出异常
*/
public func update(message: String): Md5
```

```cangjie
/*
* 完成MD5计算并返回十六进制格式的哈希值
* 返回32个字符的小写十六进制字符串
* 该方法会自动调用finalize()
*/
public func hex(): String
```

```cangjie
/*
* 返回计算结果的字符串表示
* 等同于调用hex()方法
* 返回32个字符的小写十六进制字符串
*/
public func toString(): String
```

```cangjie
/*
* 完成MD5计算并返回16字节的结果数组
* 返回包含16个字节的数组，每个字节表示为UInt8
* 该方法会自动调用finalize()
*/
public func digest(): Array<Byte>
```

```cangjie
/*
* 完成MD5计算并返回16字节的结果数组
* 功能同digest()方法
* 返回包含16个字节的数组，每个字节表示为UInt8
*/
public func array(): Array<Byte>
```

```cangjie
/*
* 完成MD5计算并返回16字节的结果数组
* 功能同digest()方法，但返回ArrayBuffer格式
* 返回包含16个字节的数组，每个字节表示为UInt8
*/
public func arrayBuffer(): Array<Byte>
```

```cangjie
/*
* 完成MD5计算
* 该方法会被其他输出方法自动调用
* 重复调用该方法没有效果
*/
public func finalize(): Unit
```

## 使用示例

```cangjie
// 基本使用
let md5 = Md5(true)
md5.update("Hello World")
let result = md5.hex()  // "b10a8db164e0754105b7a99be72e3fe5"

// 增量更新
let md5 = Md5(true)
md5.update("The quick ")
   .update("brown fox ")
   .update("jumps over ")
   .update("the lazy dog")
let result = md5.hex()  // "9e107d9d372bb6826bd81d3542a419d6"

// 获取字节数组
let md5 = Md5(true)
md5.update("Hi There")
let bytes = md5.digest()  // [91, 73, 181, 21, 243, 23, 62, 69, ...]
```