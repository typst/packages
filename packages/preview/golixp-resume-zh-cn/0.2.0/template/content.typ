// 在这里编辑简历内容。main.typ 负责选择主题和渲染。
#let name = "张三"
#let role = "后端开发工程师"

#let profile = (
  name: name,
  role: role,
  details: ([7 年工作经验], [北京], [两周内到岗]),
  contacts: (
    (icon: "phone", content: "138-0000-0000", link: "tel:+8613800000000"),
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
    (icon: "github", content: "github.com/zhangsan", link: "https://github.com/zhangsan"),
  ),
  // photo: path("photo.jpg"),
)

#let summary = [负责电商交易系统，日均处理百万笔订单。带领 5 人团队开发 AI 售后助手。]

#let experience = (
  // 同一份工作涉及多个项目时，在正文中用加粗的项目名分组。
  (
    title: [某科技有限公司],
    subtitle: [高级后端工程师],
    location: [北京],
    period: [2021.06 – 至今],
    body: [
      *AI 售后助手*
      - 按下单日期检索适用的退换货条款，为客服生成带出处的回复草稿。
      - 在 500 条脱敏工单上，混合检索将首条命中率从 78% 提升至 *93%*。

      *订单服务*
      - 为支付回调增加幂等校验，防止同一笔订单重复入账。
      - 优化 PostgreSQL 索引，将订单查询耗时从 200 ms 降至 *50 ms*。
    ],
  ),
  (
    title: [某互联网公司],
    subtitle: [后端开发工程师],
    location: [上海],
    period: [2019.07 – 2021.05],
    body: [
      - 用 Redis 预扣库存，支撑限时抢购期间每秒 *10 万次* 请求。
      - 用 Flink 按分钟汇总交易数据，供运营团队跟踪成交额和退款率。
    ],
  ),
)

// 开源项目按实际参与时间填写，可以跨越多段工作经历。
#let open-source = (
  (
    title: [分布式任务调度平台],
    subtitle: [核心维护者],
    period: [2020.03 – 至今],
    link: "https://github.com/example/scheduler",
    tags: ("Go", "gRPC", "etcd"),
    body: [
      - 修复主节点切换时重复派发任务的问题，补充故障切换测试。
      - 根据社区反馈增加分片重试，批处理任务只需重跑失败的分片。
    ],
  ),
)

// 技能可以是关键词、描述或列表。
#let skills = (
  (category: [编程语言], items: ("Go", "Python", "Java", "SQL")),
  (category: [AI 应用], items: [结合全文检索和 pgvector 搭建 RAG 服务，为大模型接入只读查询工具。]),
  (category: [后端技术], items: ("gRPC", "PostgreSQL", "Redis", "Kafka", "Flink")),
  (category: [运维与监控], items: [
    - 在 Kubernetes 上执行滚动更新和版本回退。
    - 用 Prometheus 监控模型首字延迟和工具调用失败率。
  ]),
)

#let education = (
  (
    title: [某某大学],
    subtitle: [计算机科学与技术 · 本科],
    period: [2015.09 – 2019.06],
    body: [
      GPA 3.8/4.0，获校级一等奖学金、优秀毕业生称号。\
      2018 年 5 月获 ACM-ICPC 区域赛银牌。
    ],
  ),
)

// id 标识章节，标题可以自由修改。具体分栏和顺序由主题决定。
#let data = (
  profile: profile,
  summary: summary,
  sections: (
    (id: "experience", title: [工作经历], items: experience),
    (id: "open-source", title: [开源项目], items: open-source),
    (id: "skills", title: [专业技能], items: skills),
    (id: "education", title: [教育经历], items: education),
  ),
)
