package test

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
        @Assert(hex, "28990d5bfc7fd53c88e7cee591c9fa03")
    }

    @TestCase
    func testToString() {
        let md5 = Md5(true)
        md5.update("Hi There")
        let str = md5.toString()
        @Assert(str, "28990d5bfc7fd53c88e7cee591c9fa03")
    }

    @TestCase
    func testArrayBuffer(): Unit {
        let md5 = Md5(true)
        md5.update("Hi There").hex()
        let buffer = md5.arrayBuffer()
        let target: Array<UInt8> = [91, 13, 153, 40, 60, 213, 127, 252, 229, 206, 231, 136, 3, 250, 201, 145]
        @Assert(buffer, target)
    }

    @TestCase
    func testDigest() {
        let md5 = Md5(true)
        md5.update("Hi There").hex()
        let digest = md5.digest()
        let target: Array<UInt8> = [40, 153, 13, 91, 252, 127, 213, 60, 136, 231, 206, 229, 145, 201, 250, 3]
        @Assert(digest, target)
    }

    @TestCase
    func testArray() {
        let md5 = Md5(true)
        md5.update("Hi There").hex()
        let arr = md5.array()
        let target: Array<UInt8> =  [40, 153, 13, 91, 252, 127, 213, 60, 136, 231, 206, 229, 145, 201, 250, 3]
        @Assert(arr, target)
    }


}
