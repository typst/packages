#import "@preview/modern-nuist-thesis:0.1.0": multicite, thesis, three-line-table

// 以下题目、人物和正文均为排版演示，请替换为自己的内容。

#show: thesis.with(
  // 题目较长时可用 \ 指定封面上的换行位置
  title: [气溶胶吸湿性对云凝结核\ 活化影响的理论分析],
  title-en: [Theoretical Analysis of the Effect of Aerosol Hygroscopicity on Cloud Condensation Nuclei Activation],
  author: "张三",
  author-en: "ZHANG San",
  student-id: "202200000000",
  major: "大气科学",
  college: "大气物理学院",
  college-en: "School of Atmospheric Physics",
  supervisor: "李四　教授",
  date: datetime(year: 2027, month: 5, day: 1),

  // 中英文摘要一般 150～350 字，关键词 3～5 个，外延大的排在前面
  abstract: [
    气溶胶粒子活化为云滴的能力取决于其粒径与化学组成，是认识气溶胶间接效应的基础。本文基于κ-Köhler理论，计算了氯化钠、硫酸铵和二次有机气溶胶三类典型粒子的平衡过饱和度曲线，分析了吸湿性参数和干粒径对临界过饱和度的影响。结果表明：干粒径为100 nm时，三类粒子的临界过饱和度分别为0.104%、0.150%和0.368%，吸湿性越强的粒子越容易活化；硫酸铵粒子的干粒径由50 nm增至200 nm时，临界过饱和度由0.424%降至0.053%。在所讨论的范围内，粒径变化的影响大于吸湿性变化的影响。
  ],
  keywords: ("大气气溶胶", "云凝结核", "吸湿性", "临界过饱和度"),
  abstract-en: [
    The ability of aerosol particles to activate into cloud droplets depends on their size and chemical composition, and underlies the aerosol indirect effect. Based on κ-Köhler theory, this thesis calculates the equilibrium supersaturation curves of sodium chloride, ammonium sulfate and secondary organic aerosol, and analyzes how hygroscopicity and dry diameter affect the critical supersaturation. For a dry diameter of 100 nm, the critical supersaturations are 0.104%, 0.150% and 0.368%, respectively. For ammonium sulfate, the value decreases from 0.424% to 0.053% as the dry diameter increases from 50 nm to 200 nm. Within the range considered, particle size matters more than hygroscopicity.
  ],
  keywords-en: ("atmospheric aerosol", "cloud condensation nuclei", "hygroscopicity", "critical supersaturation"),

  bibliography: read("refs.bib"),

  acknowledgement: [
    感谢指导教师在选题、理论推导和论文修改中给予的悉心指导，感谢同学们在学习与生活中的帮助，感谢家人一直以来的理解与支持。
  ],

  // 每个一级标题是一个附录；不需要附录时删去此项
  appendix: [
    = 临界过饱和度近似式的推导 <app:derivation>

    == 近似条件

    当液滴直径远大于干粒径时，对@eq:kappa 取对数并略去高阶小量，得

    $ ln S approx A / D - (kappa D_d^3) / D^3 $ <eq:approx>

    == 极值求解

    令@eq:approx 对 $D$ 的导数为零，得到临界直径

    $ D_c = sqrt((3 kappa D_d^3) / A) $ <eq:dc>

    将@eq:dc 代回@eq:approx，有 $ln S_c = 2 A \/ (3 D_c)$，整理后即为@eq:sc。

    = 计算程序

    下列Python程序用于计算@tab:critical 中的临界过饱和度。

    ```python
    import numpy as np

    # 开尔文项系数，单位 nm
    A = 4 * 0.072 * 0.018015 / (8.314 * 298.15 * 997) * 1e9

    def critical(dry, kappa):
        """返回临界直径（nm）和临界过饱和度（%）"""
        d = np.geomspace(dry * 1.0001, dry * 200, 400001)
        activity = (d**3 - dry**3) / (d**3 - dry**3 * (1 - kappa))
        s = (activity * np.exp(A / d) - 1) * 100
        i = s.argmax()
        return d[i], s[i]

    for dry in (50, 100, 200):
        for kappa in (1.28, 0.61, 0.10):
            print(dry, kappa, *critical(dry, kappa))
    ```
  ],

  // 章节编号："science"（1、1.1）、"humanities"（第一章、第一节）或 "english"
  style: "science",
)

= 前言

== 研究背景与意义

大气气溶胶是悬浮在大气中的固态和液态微粒。在实际大气中，水汽主要以气溶胶粒子为核心凝结形成云滴，能够在一定过饱和度下活化的粒子称为云凝结核#footnote[云凝结核（Cloud Condensation Nuclei，CCN）的数浓度与过饱和度有关，给出其数值时应同时注明过饱和度。]。云凝结核增多会使云滴数浓度升高、云滴尺度减小，进而增强云对短波辐射的反射@twomey1977，并影响降水的形成过程@rosenfeld2008。因此，认识气溶胶粒子的活化能力，对理解气溶胶、云和降水的相互作用具有重要意义@andreae2008。

== 国内外研究现状

Köhler最早从热力学角度描述了吸湿性粒子的凝结增长@kohler1936，相关理论已成为云微物理学的基础@sheng2003。Petters和Kreidenweis提出用单一参数κ表示粒子的吸湿性@petters2007，简化了不同化学组分粒子活化能力的比较。Dusek等的观测分析则表明，粒径对粒子活化能力的影响大于化学组成@dusek2006。

== 研究内容

本文以κ-Köhler理论为基础，比较三类典型气溶胶粒子的活化特征。@chap:theory 介绍理论与参数，@chap:result 分析吸湿性和干粒径的影响，最后给出结论与展望。

= 理论与方法 <chap:theory>

== κ-Köhler理论

溶液液滴表面的平衡水汽压同时受溶质效应和曲率效应影响。引入吸湿性参数后，平衡饱和比可表示为#multicite("kohler1936", "petters2007")

$ S(D) = (D^3 - D_d^3) / (D^3 - D_d^3 (1 - kappa)) exp(A / D) $ <eq:kappa>

$ A = (4 sigma M_w) / (R T rho_w) $ <eq:kelvin>

式中 $S$ 为平衡饱和比，$D$ 为液滴直径，$D_d$ 为干粒径，$kappa$ 为吸湿性参数，$sigma$ 为溶液表面张力，$M_w$ 为水的摩尔质量，$R$ 为普适气体常数，$T$ 为温度，$rho_w$ 为水的密度。

== 临界过饱和度

平衡饱和比的最大值对应临界饱和比 $S_c$，临界过饱和度为 $S_c - 1$。环境过饱和度高于这一数值时，粒子可以活化并继续增长。当液滴直径远大于干粒径时，有近似关系

$ ln S_c approx sqrt((4 A^3) / (27 kappa D_d^3)) $ <eq:sc>

推导过程见@app:derivation。

== 计算参数

=== 环境与物性参数

温度取298.15 K，表面张力取纯水的0.072 N/m，水的密度取997 kg/m#super[3]，由@eq:kelvin 得到 $A$ 约为2.10 nm。

=== 粒子吸湿性参数

参考文献@petters2007，氯化钠、硫酸铵和二次有机气溶胶的κ分别取1.28、0.61和0.10。

= 结果与分析 <chap:result>

== 吸湿性的影响

干粒径为100 nm时，三类粒子的平衡过饱和度曲线如@fig:kohler 所示。液滴较小时，溶质效应占主导，平衡过饱和度随直径增大而迅速升高；越过峰值后，曲率效应占主导，平衡过饱和度逐渐降低并趋近于零。

#figure(
  image("figures/kohler.svg", width: 78%),
  caption: [干粒径为100 nm时的平衡过饱和度曲线 \ 圆点表示各曲线的临界点],
) <fig:kohler>

κ越大，曲线的峰值越低，对应的临界直径越大。与氯化钠粒子相比，相同粒径的二次有机气溶胶粒子需要约3.5倍的过饱和度才能活化。

== 干粒径的影响

@fig:critical 给出了临界过饱和度随干粒径的变化。在双对数坐标中，三条曲线近似为斜率相同的直线，与@eq:sc 中临界过饱和度随干粒径的 $-3\/2$ 次方变化的关系一致。

#figure(
  image("figures/critical.svg", width: 78%),
  caption: [临界过饱和度随干粒径的变化],
) <fig:critical>

典型粒径下的计算结果见@tab:critical。硫酸铵粒子的干粒径由50 nm增至200 nm时，临界过饱和度降低约87.5%。

#figure(
  three-line-table(
    columns: (1fr, 1fr, 1fr, 1fr),
    header: ([干粒径/nm], [氯化钠], [硫酸铵], [二次有机气溶胶]),
    [50], [0.293], [0.424], [1.029],
    [100], [0.104], [0.150], [0.368],
    [200], [0.037], [0.053], [0.131],
  ),
  caption: [不同干粒径下三类粒子的临界过饱和度（%）],
) <tab:critical>

== 两种因素的比较

由@eq:sc 可知，临界过饱和度近似与 $kappa^(-1\/2)$ 和 $D_d^(-3\/2)$ 成正比。κ由0.10增至1.28时，临界过饱和度约降至原来的28%；干粒径由50 nm增至200 nm时，则降至约12.5%。这与已有观测研究中粒径作用更为重要的认识一致@dusek2006。

= 结论

本文基于κ-Köhler理论分析了气溶胶吸湿性和干粒径对云凝结核活化的影响，主要结论如下：

+ 吸湿性越强的粒子越容易活化。干粒径为100 nm时，氯化钠、硫酸铵和二次有机气溶胶的临界过饱和度分别为0.104%、0.150%和0.368%。
+ 临界过饱和度近似随干粒径的 $-3\/2$ 次方减小。在所讨论的范围内，粒径变化的影响大于吸湿性变化的影响。

本文假设粒子为内部均匀混合，且表面张力等于纯水的数值，未考虑有机物的表面活性和有限溶解度。后续可结合外场观测的粒径谱与化学组分资料，进一步检验上述结论。
