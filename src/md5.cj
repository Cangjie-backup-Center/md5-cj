package test

import std.collection.*
import std.convert.*
import std.math.*
import std.io.*
import encoding.hex.*
import std.format.*
import std.crypto.digest.*

public open class Md5 {
    private let SHIFT: Array<Int32> = [0, 8, 16, 24]
    private let EXTRA: Array<Int32> = [0x80, 0, 0, 0]
    private let HEX_CHARS: Array<Rune> = "0123456789abcdef".toRuneArray()
    private let INT32_MAX: Int64 = 2147483647
    private let INT32_MIN: Int64 = -2147483648

    private var blocks: Array<Int32>
    private var buffer8: Array<Byte>
    private var h0: Int32 = 0
    private var h1: Int32 = 0
    private var h2: Int32 = 0   
    private var h3: Int32 = 0
    private var start:  Int64 = 0
    private var bytes: Int32 = 0
    private var hBytes: Int32 = 0
    private var finalized: Bool = false
    private var hashed: Bool = false
    private var first: Bool = true
    private var lastByteIndex:  Int64 = 0

    public init(sharedMemory: Bool) {
        if (sharedMemory) {
            blocks = Array<Int32>(128, {i => 0})
            buffer8 = Array<Byte>(128, {i => 0})
        } else {
            blocks = Array<Int32>(128, {i => 0})
            buffer8 = Array<Byte>()
        }
    }

    public func update(message: String): Md5 {
        if (finalized) {
            throw Exception("MD5 has been finalized.")
        }

        let msgBytes = message.toRuneArray()
        let length = msgBytes.size
        var index : Int64 = 0
        var i : Int64 = 0
        while (index < length) {
            if (hashed) {
                hashed = false
                blocks.fill(0)
            }
            // var i = start
            // while (index < length && i < 64) {
            //     blocks[i >> 2] |= Int32((UInt32(msgBytes[index]) & 0xFF) << (i & 3) * 8)
            //     index = index + 1
            //     i += 1
            // }
            //if (isString) {
            while (index < length && i < 64) {
            
                var code = UInt32(msgBytes[index]);
                if (code < 0x80) {
                    buffer8[i] = UInt8(code);
                    i = i + 1
                } else if (code < 0x800) {
                    buffer8[i] = UInt8(0xc0 | (code >> 6));
                    i = i + 1
                    buffer8[i] = UInt8(0x80 | (code & 0x3f));
                    i = i + 1
                } else if (code < 0xd800 || code >= 0xe000) {
                    buffer8[i] = UInt8(0xe0 | (code >> 12));
                    i = i + 1
                    buffer8[i] = UInt8(0x80 | ((code >> 6) & 0x3f));
                    i = i + 1
                    buffer8[i] = UInt8(0x80 | (code & 0x3f));
                    i = i + 1
                } else {
                    //index+=1
                    code = 0x10000 + (((code & 0x3ff) << 10) | (UInt32(msgBytes[index]) & 0x3ff));
                    buffer8[i] = UInt8(0xf0 | (code >> 18));
                    i = i+1
                    buffer8[i] = UInt8(0x80 | ((code >> 12) & 0x3f));
                    i = i+1
                    buffer8[i] = UInt8(0x80 | ((code >> 6) & 0x3f));
                    i = i+1
                    buffer8[i] = UInt8(0x80 | (code & 0x3f));
                    i = i+1
                }
                index = index + 1
            }                
            //} 
            // else {
            //     if (ARRAY_BUFFER) {
            //         for (i = this.start; index < length && i < 64; ++index) {
            //             buffer8[i++] = message[index];
            //         }
            //     } else {
            //         for (i = this.start; index < length && i < 64; ++index) {
            //             blocks[i >>> 2] |= message[index] << SHIFT[i++ & 3];
            //         }
            //     }
            // }
            
            lastByteIndex = i
            bytes += Int32(i - start)
            if (i >= 64) {
                start = i - 64
                hash()
                hashed = true
            } else {
                start = i
            }
        }

        if (Int64(bytes) > 4294967295) {
            hBytes += Int32(Int64(bytes) / 4294967296)
            bytes = Int32(Int64(bytes) % 4294967296)
        }
        return this
    }

    public open func finalize() {
        if (finalized) {
            return
        }
        finalized = true
        println(lastByteIndex)
        blocks[lastByteIndex >> 2] |= EXTRA[lastByteIndex & 3]
        if (lastByteIndex >= 56) {
            if (!hashed) {
                hash()
            }
            //blocks.fill(0)
            
            blocks[0] = blocks[16];
            blocks[16] = 0;
            blocks[1] = 0;
            blocks[2] = 0;
            blocks[3] = 0;
            blocks[4] = 0;
            blocks[5] = 0;
            blocks[6] = 0;
            blocks[7] = 0;
            blocks[8] = 0;
            blocks[9] = 0;
            blocks[10] = 0;
            blocks[11] =0;
            blocks[12] = 0;
            blocks[13] = 0;
            blocks[14] = 0;
            blocks[15] = 0;
        }
        blocks[14] = bytes << 3
        blocks[15] = (hBytes << 3) | (bytes >> 29)
        println(blocks)
        hash()
    }

    private func safe_add(a: Int32, b: Int32){
        var res = Int64(a) +Int64(b)
        if (res > INT32_MAX){
            res = res - 4294967296
        } else if (res < INT32_MIN){
            res = res + 4294967296
        }
        return Int32(res)
    }

    private func new_style_add(a: Int32, b: Int32, c: Int32, d: Int32, e: Int32, f: Int32){
        return safe_add(a, safe_add(safe_add((d ^ (b & (c ^ d))) , e), f))
    }
    private func new_style_add_2(a: Int32, bc: Int32, d: Int32, e: Int32, f: Int32){
        return safe_add(a , safe_add(safe_add((bc ^ d) , e) ,f));
    }
    private func new_style_add_3(a: Int32, c: Int32, b: Int32, d:Int32, e: Int32, f: Int32){
        return safe_add(a , safe_add(safe_add((c ^ (b | !d)) , e) , f));
    }
    private func hash() {
        var a: Int32
        var b: Int32
        var c: Int32
        var d: Int32
        var bc: Int32
        var da: Int32
        if (first) {
            // a = blocks[0] - 680876937
            // a = rotate(a, 7) - 271733879
            // d = (-1732584194 ^ (a & 2004318071)) + blocks[1] - 117830708
            // d = rotate(d, 12) + a
            // c = (-271733879 ^ (d & (a ^ -271733879))) + blocks[2] - 1126478375
            // c = rotate(c, 17) + d
            // b = (a ^ (c & (d ^ a))) + blocks[3] - 1316259209
            // b = rotate(b, 22) + c

            a = blocks[0] - 680876937;
            a = (a << 7 | a >> 25) - 271733879 << 0;
            d = (-1732584194 ^ a & 2004318071) + blocks[1] - 117830708;
            d = (d << 12 | d >> 20) + a << 0;
            c = (-271733879 ^ (d & (a ^ -271733879))) + blocks[2] - 1126478375;
            c = (c << 17 | c >> 15) + d << 0;
            b = (a ^ (c & (d ^ a))) + blocks[3] - 1316259209;
            b = (b << 22 | b >> 10) + c << 0;
        } else {
            a = h0
            b = h1
            c = h2
            d = h3
            // a += (d ^ (b & (c ^ d))) + blocks[0] - 680876936
            // a = rotate(a, 7) + b
            // d += (c ^ (a & (b ^ c))) + blocks[1] - 389564586
            // d = rotate(d, 12) + a
            // c += (b ^ (d & (a ^ b))) + blocks[2] + 606105819
            // c = rotate(c, 17) + d
            // b += (a ^ (c & (d ^ a))) + blocks[3] - 1044525330
            // b = rotate(b, 22) + c
            a += (d ^ (b & (c ^ d))) + blocks[0] - 680876936;
            a = (a << 7 | a >> 25) + b << 0;
            d += (c ^ (a & (b ^ c))) + blocks[1] - 389564586;
            d = (d << 12 | d >> 20) + a << 0;
            c += (b ^ (d & (a ^ b))) + blocks[2] + 606105819;
            c = (c << 17 | c >> 15) + d << 0;
            b += (a ^ (c & (d ^ a))) + blocks[3] - 1044525330;
            b = (b << 22 | b >> 10) + c << 0;
        }
        a = new_style_add(a, b, c, d, blocks[4], - 176418897);
        a = safe_add((a << 7 | a >> 25), b);
        d = new_style_add(d, a, b, c, blocks[5], 1200080426);
        d = safe_add((d << 12 | d >> 20), a);
        c = new_style_add(c, d, a, b, blocks[6], - 1473231341);
        c = safe_add((c << 17 | c >> 15), d);
        b = new_style_add(b, c, d, a, blocks[7], - 45705983);
        b = safe_add((b << 22 | b >> 10) , c);
        a = new_style_add(a, b, c, d, blocks[8], 1770035416);
        a = safe_add((a << 7 | a >> 25) ,b);
        d = new_style_add(d, a, b, c, blocks[9], -1958414417);
        d = safe_add((d << 12 | d >> 20) , a);
        c = new_style_add(c, d, a, b, blocks[10], -42063);
        c = safe_add((c << 17 | c >> 15) , d);
        b = new_style_add(b, c, d, a, blocks[11], -1990404162);
        b = safe_add((b << 22 | b >> 10) , c);
        a = new_style_add(a, b, c, d, blocks[12], 1804603682);
        a = safe_add((a << 7 | a >> 25) , b);
        d = new_style_add(d, a, b, c, blocks[13], -40341101);
        d = safe_add((d << 12 | d >> 20) ,a);
        c = new_style_add(c, d, a, b, blocks[14], -1502002290);
        c = safe_add((c << 17 | c >> 15) , d);
        b = new_style_add(b, c, d, a, blocks[15], 1236535329);
        b = safe_add((b << 22 | b >> 10), c);
        a = new_style_add(a, d, b, c, blocks[1], -165796510);
        a = safe_add((a << 5 | a >> 27), b);
        d = new_style_add(d, c, a, b, blocks[6], -1069501632);
        d = safe_add((d << 9 | d >> 23) , a);
        c = new_style_add(c, b, d, a, blocks[11], 643717713);
        c = safe_add((c << 14 | c >> 18), d);
        b = new_style_add(b, a, c, d, blocks[0], -373897302);
        b = safe_add((b << 20 | b >> 12), c);
        a = new_style_add(a, d, b, c, blocks[5], -701558691);
        a = safe_add((a << 5 | a >> 27), b);
        d = new_style_add(d, c, a, b, blocks[10], 38016083);
        d = safe_add((d << 9 | d >> 23), a);
        c = new_style_add(c, b, d, a, blocks[15], -660478335);
        c = safe_add((c << 14 | c >> 18) , d);
        b = new_style_add(b, a, c, d, blocks[4], - 405537848);
        b = safe_add((b << 20 | b >> 12) , c);
        a = new_style_add(a, d, b, c, blocks[9], 568446438);
        a = safe_add((a << 5 | a >> 27) , b);
        d = new_style_add(d, c, a, b, blocks[14], -1019803690);
        d = safe_add((d << 9 | d >> 23) , a);
        c = new_style_add(c, b, d, a, blocks[3], - 187363961);
        c = safe_add((c << 14 | c >> 18) , d);
        b = new_style_add(b, a, c, d, blocks[8], 1163531501);
        b = safe_add((b << 20 | b >> 12) , c);
        a = new_style_add(a, d, b, c, blocks[13], -1444681467);
        a = safe_add((a << 5 | a >> 27) , b);
        d = new_style_add(d, c, a, b, blocks[2], -51403784);
        d = safe_add((d << 9 | d >> 23) , a);
        c = new_style_add(c, b, d, a, blocks[7], 1735328473);
        c = safe_add((c << 14 | c >> 18) , d);
        b = new_style_add(b, a, c, d, blocks[12], - 1926607734);
        b = safe_add((b << 20 | b >> 12),  c);
        bc = b ^ c;
        a = new_style_add_2(a, bc, d, blocks[5], - 378558);
        a = safe_add((a << 4 | a >> 28) , b << 0);
        d = new_style_add_2(d, bc, a, blocks[8], -2022574463);
        d = safe_add((d << 11 | d >> 21) , a << 0);
        da = d ^ a;
        c = new_style_add_2(c, da, b, blocks[11], 1839030562);
        c = safe_add((c << 16 | c >> 16) ,d << 0);
        b = new_style_add_2(b, da , c, blocks[14], - 35309556);
        b = safe_add((b << 23 | b >> 9) , c << 0);
        bc = b ^ c;
        a = new_style_add_2(a, bc, d, blocks[1], - 1530992060);
        a = safe_add((a << 4 | a >> 28) , b << 0);
        d = new_style_add_2(d, bc, a, blocks[4], 1272893353);
        d = safe_add((d << 11 | d >> 21) , a << 0);
        da = d ^ a;
        c = new_style_add_2(c, da, b, blocks[7], -155497632);
        c = safe_add((c << 16 | c >> 16) , d << 0);
        b = new_style_add_2(b, da , c, blocks[100], - 1094730640);
        b = safe_add((b << 23 | b >> 9) , c << 0);
        bc = b ^ c;
        a = new_style_add_2(a, bc, d, blocks[13],  681279174);
        a = safe_add((a << 4 | a >> 28) , b << 0);
        d = new_style_add_2(d, bc, a, blocks[0], -358537222);
        d = safe_add((d << 11 | d >> 21) , a << 0);
        da = d ^ a;
        c = new_style_add_2(c, da, b, blocks[3], -722521979)
        c = safe_add((c << 16 | c >> 16) , d << 0);
        b = new_style_add_2(b, da , c, blocks[6], 76029189);
        b = safe_add((b << 23 | b >> 9) , c << 0);
        bc = b ^ c;
        a = new_style_add_2(a, bc, d, blocks[9], - 640364487);
        a = safe_add((a << 4 | a >> 28) , b << 0);
        d = new_style_add_2(d, bc, a, blocks[12], -421815835);
        d = safe_add((d << 11 | d >> 21) , a << 0);
        da = d ^ a;
        c = new_style_add_2(c, da, b, blocks[15], 530742520);
        c = safe_add((c << 16 | c >> 16) , d << 0);
        b = new_style_add_2(b, da , c, blocks[2], -995338651);
        b = safe_add((b << 23 | b >> 9) , c << 0);
        a = new_style_add_3(a, c, b, d, blocks[0], - 198630844);
        a = safe_add((a << 6 | a >> 26) , b << 0);
        d = new_style_add_3(d, b, a, c, blocks[7], 1126891415);
        d = safe_add((d << 10 | d >> 22) , a << 0);
        c = new_style_add_3(c,a, d, b, blocks[14], -1416354905);
        c = safe_add((c << 15 | c >> 17) , d << 0);
        b = new_style_add_3(b, d, c, a, blocks[5], -57434055);
        b = safe_add((b << 21 | b >> 11) , c << 0);
        a = new_style_add_3(a, c, b, d, blocks[12], 1700485571);
        a = safe_add((a << 6 | a >> 26) , b << 0);
        d = new_style_add_3(d, b, a, c, blocks[3], -1894986606);
        d = safe_add((d << 10 | d >> 22) , a << 0);
        c = new_style_add_3(c,a, d, b, blocks[10], -1051523);
        c = safe_add((c << 15 | c >> 17) , d << 0);
        b = new_style_add_3(b, d, c, a, blocks[1], -2054922799);
        b = safe_add((b << 21 | b >> 11) , c << 0);
        a = new_style_add_3(a, c, b, d, blocks[8], 1873313359);
        a = safe_add((a << 6 | a >> 26) , b << 0);
        d = new_style_add_3(d, b, a, c, blocks[15], -30611744);
        d = safe_add((d << 10 | d >> 22) , a << 0);
        c = new_style_add_3(c,a, d, b, blocks[6], -1560198380);
        c = safe_add((c << 15 | c >> 17) , d << 0);
        b = new_style_add_3(b, d, c, a, blocks[13], 1309151649);
        b = safe_add((b << 21 | b >> 11) , c << 0);
        a = new_style_add_3(a, c, b, d, blocks[4], -145523070);
        a = safe_add((a << 6 | a >> 26) , b << 0);
        d = new_style_add_3(d, b, a, c, blocks[11], -1120210379);
        d = safe_add((d << 10 | d >> 22) , a << 0);
        c = new_style_add_3(c,a, d, b, blocks[2], 718787259);
        c = safe_add((c << 15 | c >> 17) , d << 0);
        b = new_style_add_3(b, d, c, a, blocks[9], -343485551);
        b = safe_add((b << 21 | b >> 11) , c << 0);
        // a = new_style_add(a, b, c, d, blocks[4], - 176418897)
        // a = safe_add(rotate(a, 7), b)
        // d = new_style_add(d, a, b, c, blocks[5], 1200080426)
        // d = safe_add(rotate(d, 12), a)
        // c = new_style_add(c, d, a, b, blocks[6], - 1473231341)
        // c = safe_add(rotate(c, 17), d)
        // b = new_style_add(b, c, d, a, blocks[7], - 45705983)
        // b = safe_add(rotate(b, 22) , c)
        // a = new_style_add(a, b, c, d, blocks[8], 1770035416)
        // a = safe_add(rotate(a, 7) ,b)
        // d = new_style_add(d, a, b, c, blocks[9], -1958414417)
        // d = safe_add(rotate(d, 12) , a)
        // c = new_style_add(c, d, a, b, blocks[10], -42063)
        // c = safe_add(rotate(c, 17) , d)
        // b = new_style_add(b, c, d, a, blocks[11], -1990404162)
        // b = safe_add(rotate(b, 22) , c)
        // a = new_style_add(a, b, c, d, blocks[12], 1804603682)
        // a = safe_add(rotate(a, 7) , b)
        // d = new_style_add(d, a, b, c, blocks[13], -40341101)
        // d = safe_add(rotate(d, 12) ,a)
        // c = new_style_add(c, d, a, b, blocks[14], -1502002290)
        // c = safe_add(rotate(c, 17) , d)
        // b = new_style_add(b, c, d, a, blocks[15], 1236535329)
        // b = safe_add(rotate(b, 22), c)
        // a = new_style_add(a, d, b, c, blocks[1], -165796510)
        // a = safe_add(rotate(a, 5), b)
        // d = new_style_add(d, c, a, b, blocks[6], -1069501632)
        // d = safe_add(rotate(d, 9) , a)
        // c = new_style_add(c, b, d, a, blocks[11], 643717713)
        // c = safe_add(rotate(c, 14), d)
        // b = new_style_add(b, a, c, d, blocks[0], -373897302)
        // b = safe_add(rotate(b, 20), c)
        // a = new_style_add(a, d, b, c, blocks[5], -701558691)
        // a = safe_add(rotate(a, 5), b)
        // d = new_style_add(d, c, a, b, blocks[10], 38016083)
        // d = safe_add(rotate(d, 9), a)
        // c = new_style_add(c, b, d, a, blocks[15], -660478335)
        // c = safe_add(rotate(c, 14) , d)
        // b = new_style_add(b, a, c, d, blocks[4], - 405537848)
        // b = safe_add(rotate(b, 20) , c)
        // a = new_style_add(a, d, b, c, blocks[9], 568446438)
        // a = safe_add(rotate(a, 5) , b)
        // d = new_style_add(d, c, a, b, blocks[14], -1019803690)
        // d = safe_add(rotate(d, 9) , a)
        // c = new_style_add(c, b, d, a, blocks[3], - 187363961)
        // c = safe_add(rotate(c, 14) , d)
        // b = new_style_add(b, a, c, d, blocks[8], 1163531501)
        // b = safe_add(rotate(b, 20) , c)
        // a = new_style_add(a, d, b, c, blocks[13], -1444681467)
        // a = safe_add(rotate(a, 5) , b)
        // d = new_style_add(d, c, a, b, blocks[2], -51403784)
        // d = safe_add(rotate(d, 9) , a)
        // c = new_style_add(c, b, d, a, blocks[7], 1735328473)
        // c = safe_add(rotate(c, 14) , d)
        // b = new_style_add(b, a, c, d, blocks[12], - 1926607734)
        // b = safe_add(rotate(b, 20),  c)
        if (first) {
            h0 = safe_add(a,1732584193)
            h1 = safe_add(b, - 271733879)
            h2 = safe_add(c, - 1732584194)
            h3 = safe_add(d , 271733878)
            first = false
        } else {
            h0 = safe_add(h0,a)
            h1 = safe_add(h1,b)
            h2 = safe_add(h2,c)
            h3 = safe_add(h3,d)
        }
    }

    public func hex(): String {
        finalize()
        var hexString = StringBuilder()
        let values = [h0, h1, h2, h3]
        for (value in values) {
            for (i in [4,0,12,8,20,16,28,24]){
                hexString.append(HEX_CHARS[(Int64(value) >> i) & 0x0F])
            }
        }
        return hexString.toString()
    }

    public func toString(): String {
        return hex()
    }

    public func digest(): Array<UInt8> {
        finalize();
        return [
        UInt8(h0 & 0xFF), UInt8((h0 >> 8) & 0xFF), UInt8((h0 >> 16) & 0xFF), UInt8((h0 >> 24) & 0xFF),
        UInt8(h1 & 0xFF), UInt8((h1 >> 8) & 0xFF), UInt8((h1 >> 16) & 0xFF), UInt8((h1 >> 24) & 0xFF),
        UInt8(h2 & 0xFF), UInt8((h2 >> 8) & 0xFF), UInt8((h2 >> 16) & 0xFF), UInt8((h2 >> 24) & 0xFF),
        UInt8(h3 & 0xFF), UInt8((h3 >> 8) & 0xFF), UInt8((h3 >> 16) & 0xFF), UInt8((h3 >> 24) & 0xFF)
        ];
    }

    public func array():  Array<UInt8> {
        return digest();
    }

    public func arrayBuffer():Array<UInt8> {
        finalize();
        let buffer = Array<Byte>(16, {i => 0})
        var offset = 0

        // Convert Int64 to bytes
        for (value in [h0, h1, h2, h3]) {
            buffer[offset] = UInt8((value >> 24) & 0xFF)
            buffer[offset + 1] = UInt8((value >> 16) & 0xFF)
            buffer[offset + 2] = UInt8((value >> 8) & 0xFF)
            buffer[offset + 3] = UInt8(value & 0xFF)
            offset += 4
        }

        return buffer
    }

}

public class HmacMd5 <: Md5 {
    private var oKeyPad: Array<Byte> = Array(64, {i => 0})
    private var iKeyPad: Array<Byte> = Array(64, {i => 0})
    private var inner: Bool = true
    private var sharedMemory: Bool

    init(key: String, sharedMemory: Bool) {
        super(sharedMemory)
        this.sharedMemory = sharedMemory

        var keyBytes = formatMessage(key)
        if (keyBytes.size > 0) {
            let byteStream = ArrayList<Byte>()
            var i = 0
            for (ch0 in key.toRuneArray()) {
                var ch = UInt32(ch0)
                if (ch < 0x80) {
                    byteStream.append(UInt8(ch))
                } else if (ch < 0x800) {
                    byteStream.append(UInt8(0xc0 | (ch >> 6)))
                    byteStream.append(UInt8(0x80 | (ch & 0x3f)))
                } else if (ch < 0xd800 || ch >= 0xe000) {
                    byteStream.append(UInt8(0xe0 | (ch >> 12)))
                    byteStream.append(UInt8(0x80 | ((ch >> 6) & 0x3f)))
                    byteStream.append(UInt8(0x80 | (ch & 0x3f)))
                } else {
                    // Handle surrogate pairs
                    let code = 0x10000 + (((ch & 0x3ff) << 10) | (UInt32(key[i]) & 0x3ff))
                    i = i + 1
                    byteStream.append(UInt8(0xf0 | (code >> 18)))
                    byteStream.append(UInt8(0x80 | ((code >> 12) & 0x3f)))
                    byteStream.append(UInt8(0x80 | ((code >> 6) & 0x3f)))
                    byteStream.append(UInt8(0x80 | (code & 0x3f)))
                }
            }
            keyBytes = byteStream.toString().toRuneArray()
        }
        if (keyBytes.size > 64) {
            keyBytes = Md5(true).update(keyBytes.toString()).hex().toRuneArray()
        }

        for (i in 0..63) {
            var b : UInt8 = 0
            if (i < keyBytes.size) {
                b = UInt8(UInt32(keyBytes[i]))
            }
            oKeyPad[i] = 0x5c ^ b
            iKeyPad[i] = 0x36 ^ b
        }

        this.update(iKeyPad.toString())
        this.inner = true
    }

    public override func finalize() {
        super.finalize()
        if (inner) {
            this.inner = false
            let md5Outer = Md5(sharedMemory)
            let innerHash = md5Outer.hex()
            md5Outer.update(oKeyPad.toString())
            md5Outer.update(innerHash)
            md5Outer.finalize()
        }
    }
    
    private func formatMessage(key: String): Array<Rune> {
        // 将字符串转换为UTF-8字节数组
        return key.toRuneArray()
    }
}

main() {
    let md5 = Md5(true)
    md5.update("Hi There")
    println(md5.hex())
    println(md5.digest())
    println(md5.arrayBuffer())
}