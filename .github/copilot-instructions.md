
# 项目测试规范

## 技术栈与目录

- 测试框架：Playwright + TypeScript
- 测试文件放在 `tests/` 下，按模块建子目录
- 页面元素与操作封装在 `pages/`（Page Object Model）
- 测试数据放在 `tests/fixtures/`

## 编写要求

- 每个用例必须独立，不依赖其他用例的执行顺序
- 优先使用 `getByRole`、`getByTestId` 等稳定定位器，禁止使用脆性的 XPath 或长 CSS 选择器
- 禁止使用固定 `waitForTimeout`，改用断言自动等待
- 覆盖正常流程、关键异常和边界值，并在 `test` 标题中写清测试意图

## 执行与验证

- 运行单个测试文件：`npx playwright test <文件路径>`
- 如果测试失败，先判断是定位器/断言问题，还是业务逻辑本身的问题，不要为了通过测试而放宽断言
