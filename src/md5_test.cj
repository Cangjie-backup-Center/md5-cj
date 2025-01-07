/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package md5

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class md5_test {
    @TestCase
    func testHex(): Unit {
        let md5 = Md5(true)
        md5.update("Hi There")
        let hex = md5.hex()
        @Assert(hex, "5b49b515f3173e4540b7d39bb57a4482")
    }

    @TestCase
    func testToString() {
        let md5 = Md5(true)
        md5.update("Hi There")
        let str = md5.toString()
        @Assert(str, "5b49b515f3173e4540b7d39bb57a4482")
    }

    @TestCase
    func testArrayBuffer(): Unit {
        let md5 = Md5(true)
        md5.update("Hi There").hex()
        let buffer = md5.arrayBuffer()
        let target: Array<UInt8> = [91, 73, 181, 21, 243, 23, 62, 69, 64, 183, 211, 155, 181, 122, 68, 130]
        @Assert(buffer, target)
    }

    @TestCase
    func testDigest() {
        let md5 = Md5(true)
        md5.update("Hi There").hex()
        let digest = md5.digest()
        let target: Array<UInt8> = [91, 73, 181, 21, 243, 23, 62, 69, 64, 183, 211, 155, 181, 122, 68, 130]
        @Assert(digest, target)
    }

    @TestCase
    func testArray() {
        let md5 = Md5(true)
        md5.update("Hi There").hex()
        let arr = md5.array()
        let target: Array<UInt8> =  [91, 73, 181, 21, 243, 23, 62, 69, 64, 183, 211, 155, 181, 122, 68, 130]
        @Assert(arr, target)
    }

    @TestCase
    func testEmptyString() {
        let md5 = Md5(true)
        md5.update("")
        let hex = md5.hex()
        @Assert(hex, "d41d8cd98f00b204e9800998ecf8427e")
    }

    @TestCase
    func testLongString() {
        let md5 = Md5(true)
        md5.update("The quick brown fox jumps over the lazy dog")
        let hex = md5.hex()
        @Assert(hex, "9e107d9d372bb6826bd81d3542a419d6")
    }

    @TestCase
    func testLongStringWithPeriod() {
        let md5 = Md5(true)
        md5.update("The quick brown fox jumps over the lazy dog.")
        let hex = md5.hex()
        @Assert(hex, "e4d909c290d0fb1ca068ffaddf22cbd0")
    }

    @TestCase
    func testLongStringWithPeriod1() {
        let md5 = Md5(true)
        md5.update("¢")      // U+00A2 - 欧分符号
        md5.update("π")      // U+03C0 - 希腊字母 pi
        let hex = md5.hex()
        @Assert(hex, "9529ef36b08412ff69f70b4e5711267d")
    }

    @TestCase
    func testLongStringWithPeriod2() {
        let md5 = Md5(true)
        md5.update("🌍")     // U+1F30D - 地球表情
        md5.update("🚀")     // U+1F680 - 火箭表情        
        let hex = md5.hex()
        @Assert(hex, "4788b566f2959e636ac9f8f822764b6e")
    }

    @TestCase
    func testMultipleUpdates() {
        let md5 = Md5(true)
        md5.update("The quick ")
        md5.update("brown fox ")
        md5.update("jumps over ")
        md5.update("the lazy dog")
        let hex = md5.hex()
        @Assert(hex, "9e107d9d372bb6826bd81d3542a419d6")
    }
}
