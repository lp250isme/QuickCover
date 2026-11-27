import Testing

@testable import QuickCover

/// Taiwan formats (fork addition): mobile, national ID / resident certificate, dashed plates.
struct TaiwanRuleTests {

    private func rules(_ line: String) -> Set<TextRule> {
        Set(TextRuleMatcher.matches(in: line).map(\.rule))
    }

    @Test
    func taiwanFormats() {
        #expect(rules("手機 0912345678") == [.phone])
        #expect(rules("手機 0912-345-678") == [.phone])
        #expect(rules("+886 912 345 678") == [.phone])
        #expect(rules("身分證字號 A123456789") == [.idNumber])
        #expect(rules("居留證 AC01234567") == [.idNumber])
        #expect(rules("居留證 A800000014") == [.idNumber])
        #expect(rules("車牌 ABC-1234") == [.plate])
        #expect(rules("車牌 AB-1234") == [.plate])
        #expect(rules("機車 123-ABC") == [.plate])
        #expect(rules("車號 1234-AB") == [.plate])
    }

    @Test
    func taiwanLookalikesStayOut() {
        #expect(rules("訂單號：QC-2026-8849102") != [.plate])
        #expect(rules("匯款備註 PO-2026-1188") != [.plate])
        #expect(rules("型號 iPhone-17") == [])
        #expect(rules("市話 02-2345-6789") != [.phone])
        #expect(rules("共 3 件，合計 128 元") == [])
    }

    @Test
    func mainlandFormatsStillWork() {
        #expect(rules("收货人电话 13812345678") == [.phone])
        #expect(rules("身份证号 11010119900307777X") == [.idNumber])
        #expect(rules("京A12345") == [.plate])
    }

    @Test
    func traditionalLabelsAndTaiwanAddresses() {
        let lines = [
            "聯絡人：王小明",
            "收件地址：台北市大安區忠孝東路四段1號5樓",
            "統一編號 12345678",
            "訂單編號：TW20261128",
            "帳號 kv_test_01",
            "新北市板橋區文化路一段188巷",
            "今天天氣很好",
            "共 3 件，合計 128 元",
        ]
        #expect(AppleIntelligenceAdvisor.contextualSensitiveIndices(in: lines) == [0, 1, 2, 3, 4, 5])
        // Simplified labels still work.
        #expect(AppleIntelligenceAdvisor.contextualSensitiveIndices(in: ["联系人：张三", "北京市朝阳区建国路88号"]) == [0, 1])
    }
}
