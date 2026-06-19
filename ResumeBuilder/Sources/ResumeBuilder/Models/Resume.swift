import Foundation

struct ResumeItem: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var details: String

    init(id: UUID = UUID(), title: String = "", details: String = "") {
        self.id = id
        self.title = title
        self.details = details
    }
}

struct ResumeSection: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var items: [ResumeItem]

    init(id: UUID = UUID(), title: String = "", items: [ResumeItem] = []) {
        self.id = id
        self.title = title
        self.items = items
    }
}

struct Resume: Equatable, Codable {
    var title: String
    var photoPath: String?
    var sections: [ResumeSection]

    init(title: String = "个人简历", photoPath: String? = nil, sections: [ResumeSection] = []) {
        self.title = title
        self.photoPath = photoPath
        self.sections = sections
    }

    static var `default`: Resume {
        Resume(
            title: "个人简历",
            photoPath: nil,
            sections: [
                ResumeSection(
                    title: "基本信息",
                    items: [
                        ResumeItem(title: "姓名：张三"),
                        ResumeItem(title: "政治面貌：共青团员"),
                        ResumeItem(title: "民族：汉族"),
                        ResumeItem(title: "出生年月：2000年1月"),
                        ResumeItem(title: "现居：北京"),
                        ResumeItem(title: "毕业学校：示例大学"),
                        ResumeItem(title: "电话：13800000000"),
                        ResumeItem(title: "电子邮箱：zhangsan@example.com")
                    ]
                ),
                ResumeSection(
                    title: "教育背景",
                    items: [
                        ResumeItem(title: "2018.9-2022.6         示例大学              计算机科学与技术    /  本科")
                    ]
                ),
                ResumeSection(
                    title: "项目经历",
                    items: [
                        ResumeItem(
                            title: "· 某电商平台用户行为分析项目       - 项目负责人",
                            details: """
使用 Python 和 SQL 对用户行为数据进行清洗与特征工程，构建用户画像体系；
基于协同过滤算法设计推荐系统原型，提升推荐准确率约 15%；
利用 Tableau 搭建数据可视化看板，向团队展示关键指标变化趋势。
"""
                        ),
                        ResumeItem(
                            title: "· 某智能客服对话系统            - 核心开发",
                            details: """
基于 Transformer 架构微调预训练语言模型，优化意图识别与实体抽取能力；
设计多轮对话状态管理模块，提升上下文理解准确率；
参与系统压测与性能优化，将响应延迟降低至 200ms 以内。
"""
                        ),
                        ResumeItem(title: "· 通过 CET-6 考试，具备良好的英文读写能力")
                    ]
                ),
                ResumeSection(
                    title: "实习经历",
                    items: [
                        ResumeItem(title: "2022年7月至2023年1月，某科技公司：参与后端服务开发与维护，编写单元测试；"),
                        ResumeItem(
                            title: "2023年4月至2024年5月，某互联网企业：负责数据分析与报表自动化工作，",
                            details: "包括搭建数据管道、编写自动化脚本，以及定期输出运营数据分析报告。"
                        )
                    ]
                )
            ]
        )
    }
}
