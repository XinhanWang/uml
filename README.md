# 微波炉系统 UML 建模

本仓库收录了"微波炉控制系统"课程的完整 UML 设计成果，使用 PlantUML 描述，并通过 PlantUML 渲染为 PNG / SVG 两套图片以便查阅。

## 仓库简介

> 基于 PlantUML 的微波炉控制系统完整建模：覆盖系统用例、业务概念、结构设计、部署、组件交互，以及加热 / 童锁 / 故障日志 / 固件升级 / 自检 / 音量 等核心用例的类图、序列图与状态机。

## 目录结构

每个 UML 图以 `<模块>-<类型>.uml` 的形式命名，并附带同名的 `.png` 与 `.svg` 两种渲染产物。

```
.
├── microwave-system-usecase.{uml,png,svg}        系统用例图
├── microwave-system-sequence.{uml,png,svg}       系统序列图
├── microwave-business-concept-class.{uml,png,svg} 业务概念类图
├── microwave-component.{uml,png,svg}             组件图
├── microwave-component-interaction.{uml,png,svg} 组件交互图
├── microwave-deployment.{uml,png,svg}            部署图
├── microwave-control-state.{uml,png,svg}         控制状态图
├── microwave-heat-state.{uml,png,svg}            加热状态图
│
├── microwave-design-main.{uml,png,svg}           设计主图（总览）
├── microwave-design-package.{uml,png,svg}        设计包图
├── microwave-design-controller.{uml,png,svg}     控制器子系统
├── microwave-design-hardware.{uml,png,svg}       硬件子系统
├── microwave-design-ui.{uml,png,svg}             UI 子系统
├── microwave-design-safety.{uml,png,svg}         安全子系统
├── microwave-design-support.{uml,png,svg}        支持子系统
│
├── microwave-childlock-{class,sequence,state}.{uml,png,svg}     童锁
├── microwave-faultlog-{class,sequence,state}.{uml,png,svg}      故障日志
├── microwave-firmware-{class,sequence,state}.{uml,png,svg}      固件升级
├── microwave-selfcheck-{class,sequence,state}.{uml,png,svg}     系统自检
├── microwave-volume-{class,sequence,state}.{uml,png,svg}        提示音量
│
└── 王心瀚-设计课程报告.docx                       课程报告原稿
```

## 建模层次一览

| 层次        | 视图                                    | 文件                                                       |
| :---------- | :-------------------------------------- | :--------------------------------------------------------- |
| 业务建模    | 业务概念类图                            | `microwave-business-concept-class`                         |
| 需求建模    | 系统用例图                              | `microwave-system-usecase`                                 |
| 需求建模    | 系统序列图                              | `microwave-system-sequence`                                |
| 分析 / 设计 | 组件图                                  | `microwave-component`                                      |
| 分析 / 设计 | 组件交互图                              | `microwave-component-interaction`                          |
| 设计        | 设计主图                                | `microwave-design-main`                                    |
| 设计        | 设计包图                                | `microwave-design-package`                                 |
| 设计        | 控制器 / 硬件 / UI / 安全 / 支持 子系统 | `microwave-design-{controller,hardware,ui,safety,support}` |
| 部署        | 部署图                                  | `microwave-deployment`                                     |
| 用例细化    | 童锁                                    | `microwave-childlock-{class,sequence,state}`               |
| 用例细化    | 故障日志                                | `microwave-faultlog-{class,sequence,state}`                |
| 用例细化    | 固件升级                                | `microwave-firmware-{class,sequence,state}`                |
| 用例细化    | 系统自检                                | `microwave-selfcheck-{class,sequence,state}`               |
| 用例细化    | 提示音量                                | `microwave-volume-{class,sequence,state}`                  |
| 行为建模    | 控制状态机                              | `microwave-control-state`                                  |
| 行为建模    | 加热状态机                              | `microwave-heat-state`                                     |

## 系统参与者与用例

- **用户**：加热食物、管理童锁、调节提示音量
- **维修技师**（继承自用户）：执行系统自检、查看故障日志、更新控制固件

## 子系统划分

- **Controller（控制器）**：核心控制逻辑
- **Hardware（硬件）**：磁控管、传感器、门开关等硬件抽象
- **UI（人机界面）**：按键 / 显示屏交互
- **Safety（安全）**：门联锁、过温保护等安全机制
- **Support（支持）**：日志、固件、自检等维护功能

## 渲染与查看

### 在线查看 SVG / PNG

仓库内已渲染好的 `.png` / `.svg` 可直接在 GitHub、IDE 或浏览器中查看。

### 本地重新渲染

使用 PlantUML jar 渲染单个文件：

```bash
java -jar plantuml.jar microwave-system-usecase.uml
```

或批量渲染所有 UML 文件（Windows PowerShell）：

```powershell
Get-ChildItem -Filter *.uml | ForEach-Object {
    java -jar plantuml.jar $_.FullName
}
```

## 环境与依赖

- [PlantUML](https://plantuml.com/)（推荐 Java 11+）
- 可选：VS Code 插件 _PlantUML_、IntelliJ IDEA 插件 _PlantUML Integration_

## 作者

- 王心瀚

## 相关文档

- 课程报告原稿：[`王心瀚-设计课程报告.docx`](./王心瀚-设计课程报告.docx)
