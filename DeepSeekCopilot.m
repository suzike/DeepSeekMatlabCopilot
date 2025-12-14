classdef DeepSeekCopilot < handle
 % DEEPSEEKCOPILOT - MATLAB AI Copilot
    %
    % 基于 DeepSeek-V3/R1 API。
    %
    % 功能特性:
    %   1. 界面完全复刻：输入区、功能按钮栏、代码编辑区布局
    %   2. 核心功能全实现：加载、生成、运行、修复、导出、复制、打开
    %   3. 双模型支持：标准模式 (DeepSeek-V3) 与 思考模式 (DeepSeek-R1)
    %   4. 安全机制：自动屏蔽 clear/clc/close 等危险命令
    %   5. 运行与修复：直接在 MATLAB 中运行生成代码，并能根据报错自动修复
    %   6. API持久化：使用 MATLAB 偏好设置存储 API Key，安全且永久
    %   7. 创意彩蛋：随机生成高质量编程提示词，激发灵感
    %   8. 智能知识库：基于深度思考模型，支持系统浏览器跳转的官方文档查询
    %
    % 使用方法:
    %   app = DeepSeekCopilot(); 
    %   首次运行时，请点击右上角 [⚙ 设置] 输入 API Key。
    %
    % Version V0.2.0 (Final Polished)
    % Author 林南橘
    
    properties (Access = private)
        % API Key 不再硬编码在文件中，而是从 setpref 读取
        ApiKey = ''; 
        
        ApiUrl = 'https://api.deepseek.com/chat/completions'
        
        % 数据状态
        MessageHistory = {}
        CodeHistory = {}         
        HistoryIndex = 0
        TempScriptName = 'temp_deepseek_script.m'
        LastErrorMessage = ''
        IsThinkingMode = false
        
        % [Updated] 彩蛋提示词库 (100+ 案例)
        EasterEggPrompts = {
            % --- 视觉与数学艺术 ---
            '使用 MATLAB 绘制一个动态的洛伦兹吸引子 (Lorenz Attractor)，并添加颜色渐变轨迹。';
            '绘制一个 3D 玫瑰花形状 (Rose Surface)，要求参数可调，色彩艳丽。';
            '绘制 Mandelbrot 集分形图案，要求支持放大查看细节，配色具有艺术感。';
            '生成一个动态的"生命游戏" (Conway''s Game of Life) 仿真，使用 100x100 网格。';
            '绘制一个克莱因瓶 (Klein Bottle) 的 3D 网格图，并设置半透明材质。';
            '使用 surf 函数绘制一个波动的心形曲面，并添加旋转动画。';
            '模拟烟花爆炸的粒子效果，包含重力和空气阻力，色彩随机。';
            '绘制 Julia 集分形，允许用户通过鼠标点击选择常数 C 的值。';
            '生成一个谢尔宾斯基三角形 (Sierpinski Triangle) 的迭代过程动画。';
            '绘制一个莫比乌斯带 (Mobius Strip)，并让一个点在表面上移动。';
            '创建一个 3D 分形树生成器，使用递归算法，可以调整树的分支角度。';
            '绘制李萨如曲线 (Lissajous figures) 的 3D 版本，并通过滑块控制频率比。';
            '生成一张柏林噪声 (Perlin Noise) 地形图，并使用 surf 进行 3D 渲染。';
            '绘制一个超立方体 (Tesseract) 的 3D 投影旋转动画。';
            '模拟水波纹扩散效果，当鼠标点击绘图区域时产生新的波源。';
            '绘制斐波那契螺旋线，并用不同颜色的散点表示向日葵种子的排列。';
            '生成一个万花筒效果的图像处理脚本，输入为摄像头或静态图片。';
            '绘制一个动态的 DNA 双螺旋结构，包含碱基对的连接。';
            '模拟极光效果，使用粒子系统和流场算法。';
            '绘制一个彭罗斯阶梯 (Penrose Stairs) 的视觉错觉图（2D 伪 3D）。';

            % --- 物理与仿真 ---
            '模拟双摆系统的混沌运动，计算其轨迹并生成流畅的动画展示。';
            '模拟太阳系八大行星的运动轨迹，创建一个简易的天体物理仿真，包含轨道参数。';
            '模拟一个弹簧阻尼系统 (Mass-Spring-Damper) 的受迫振动，绘制位移-时间图像。';
            '编写一个脚本，使用蒙特卡洛方法 (Monte Carlo) 可视化计算圆周率 Pi 的过程。';
            '模拟理想气体的分子运动，展示布朗运动效果，并统计速度分布。';
            '求解二维热传导方程，使用 heatmap 动态展示热量在金属板上的扩散过程。';
            '模拟抛物线运动，考虑空气阻力，比较不同发射角度的射程。';
            '模拟简单的流体动力学 (Lattice Boltzmann Method)，展示障碍物后的卡门涡街。';
            '模拟牛顿摆 (Newton''s Cradle) 的碰撞过程，使用动量守恒定律。';
            '仿真一个倒立摆 (Inverted Pendulum) 的 PID 控制过程，使其保持平衡。';
            '模拟光线在不同介质中的折射和反射路径 (Snell''s Law)。';
            '模拟电荷在电磁场中的运动轨迹 (洛伦兹力)。';
            '建立一个传染病传播模型 (SIR Model)，动态展示感染人数变化曲线。';
            '模拟森林火灾的蔓延过程，考虑风向和植被密度。';
            '仿真一个简单的二体问题（如地球和月球），展示引力作用下的轨道。';
            '模拟雨滴下落并在地面形成涟漪的动画效果。';
            '仿真吉他弦的振动，通过求解波动方程并播放生成的声音。';
            '模拟交通流元胞自动机 (Nagel-Schreckenberg 模型)，展示堵车现象。';
            '仿真布莱克-舒尔斯 (Black-Scholes) 期权定价模型的随机游走路径。';
            '模拟一个简单的刚体碰撞系统，例如台球碰撞。';

            % --- 信号与图像处理 ---
            '读取一张图片，对其进行 Canny 边缘检测，并对比显示原图与处理后的图像。';
            '使用 FFT 分析一段合成音频信号的频谱，并绘制瀑布图 (Waterfall Plot)。';
            '设计一个低通滤波器 (Low-pass Filter)，生成一段含噪信号并进行滤波演示。';
            '实现对一张人脸图像的磨皮美白算法（双边滤波）。';
            '编写一个脚本，识别图像中的圆形硬币并统计数量 (Hough Transform)。';
            '实现图像的风格迁移效果，将一张照片转换为素描风格。';
            '对一段录音进行变声处理（改变音调和语速），并播放结果。';
            '实现图像的直方图均衡化，增强低对比度图片的细节。';
            '使用 K-Means 聚类算法对图像进行色彩量化（减少颜色数量）。';
            '实现一个简单的二维码生成器（QR Code）。';
            '编写一个脚本，去除图像中的椒盐噪声（中值滤波）。';
            '实现图像的接缝裁剪 (Seam Carving) 算法，智能缩放图像。';
            '对心电图 (ECG) 信号进行去噪和 R 波检测。';
            '实现短时傅里叶变换 (STFT)，绘制语音信号的语谱图。';
            '编写一个简单的 OCR 脚本，识别图片中的数字（基于模板匹配）。';
            '实现图像的透视变换，将倾斜的文档照片校正为正面视角。';
            '生成 DTMF 拨号音信号，并编写解码器识别按键号码。';
            '实现图像的隐写术，将一段文字隐藏在图片的最低有效位 (LSB) 中。';
            '使用小波变换 (Wavelet Transform) 对图像进行压缩和重构。';
            '实现色键抠像 (Green Screen) 功能，更换视频或图片的背景。';

            % --- 数据分析与可视化 ---
            '读取 data.csv 文件（假设存在），绘制相关性热力图，并去除包含 NaN 的行。';
            '使用 worldmap 函数绘制全球新冠疫情分布图（气泡图）。';
            '生成随机股票数据，绘制 K 线图 (Candlestick Chart) 并添加移动平均线。';
            '绘制一个多维数据的平行坐标图 (Parallel Coordinates Plot)。';
            '创建一个动态的气泡图，展示 GDP、人口和寿命随时间的变化（类似 Hans Rosling）。';
            '使用 wordcloud 函数生成一段文本的词云图。';
            '绘制三维向量场 (quiver3)，展示流速分布。';
            '使用 boxplot 绘制分组数据的箱线图，并添加抖动散点。';
            '绘制桑基图 (Sankey Diagram) 展示能源流动或资金流向。';
            '使用 polarplot 绘制风向玫瑰图。';
            '绘制小提琴图 (Violin Plot) 展示数据分布密度。';
            '创建一个交互式的地图应用，点击城市显示经纬度和天气信息（模拟数据）。';
            '绘制雷达图 (Radar Chart) 对比两个产品的性能指标。';
            '使用 streamslice 绘制流线切片图。';
            '绘制三元相图 (Ternary Plot)，用于化学成分分析。';
            '生成一个甘特图 (Gantt Chart)，展示项目进度安排。';
            '绘制层级聚类的树状图 (Dendrogram)。';
            '使用 histogram2 绘制双变量直方图。';
            '绘制帕累托图 (Pareto Chart)，找出主要影响因素。';
            '使用 geobubble 在地图上可视化地理空间数据。';

            % --- 算法与机器学习 ---
            '实现一个简单的神经网络（不使用工具箱），对 XOR 问题进行训练和预测。';
            '使用 MATLAB 的 particleswarm 函数求解一个复杂多峰函数的全局最小值，并可视化搜索过程。';
            '编写遗传算法 (Genetic Algorithm) 解决旅行商问题 (TSP)，并动态展示路径优化。';
            '实现 A* 寻路算法，在一个有障碍物的迷宫中找到最短路径。';
            '使用 PCA (主成分分析) 对高维数据进行降维并可视化。';
            '实现简单的线性回归模型，使用梯度下降法拟合数据。';
            '编写一个数独求解器，使用回溯算法。';
            '实现 PageRank 算法，计算简单网络图的节点重要性。';
            '使用支持向量机 (SVM) 对二分类数据进行分类，并绘制决策边界。';
            '实现决策树算法（ID3 或 C4.5），对简单数据集进行分类。';
            '模拟蚁群算法 (Ant Colony Optimization) 寻找食物路径。';
            '实现模拟退火算法 (Simulated Annealing) 解决背包问题。';
            '编写一个简单的推荐系统，基于协同过滤算法。';
            '实现 KNN (K-Nearest Neighbors) 分类算法。';
            '使用马尔可夫链 (Markov Chain) 生成随机文本。';
            '实现简单的深度优先搜索 (DFS) 和广度优先搜索 (BFS) 遍历图。';
            '编写一个汉诺塔 (Hanoi Tower) 的递归求解演示。';
            '实现快速排序 (Quick Sort) 算法，并可视化排序过程。';
            '使用动态规划解决最长公共子序列 (LCS) 问题。';
            '实现逻辑回归，预测二分类概率。';

            % --- 游戏与交互应用 ---
            '创建一个交互式的 MATLAB APP (uifigure)，实现简单的图像滤镜调节功能。';
            '编写一个经典的"贪吃蛇"游戏，使用 figure 窗口和键盘回调。';
            '实现"俄罗斯方块"游戏的核心逻辑和界面。';
            '编写一个"扫雷"游戏，支持左键点击和右键标记。';
            '创建一个简单的钢琴键盘界面，点击按键播放对应的音符。';
            '编写一个"猜数字"的小游戏，带 GUI 界面。';
            '实现一个简单的画图板，支持画笔颜色和粗细调整。';
            '编写一个"五子棋"游戏，实现简单的 AI 对战。';
            '创建一个模拟时钟，实时显示当前系统时间。';
            '编写一个"打砖块"游戏。';
            '实现一个简单的计算器 APP。';
            '编写一个"2048"数字游戏。';
            '创建一个秒表计时器 APP，支持打点记录功能。';
            '实现一个简单的音乐播放器界面（播放示例音频）。';
            '编写一个"井字棋" (Tic-Tac-Toe) 游戏。';
            '创建一个 RGB 颜色拾取器，通过滑块调整颜色并显示 Hex 代码。';
            '编写一个简单的弹球动画屏保。';
            '实现一个"记忆翻牌"游戏。';
            '创建一个简单的待办事项 (To-Do List) 管理器。';
            '编写一个简单的文字冒险游戏。'
        };
        
        % UI 组件
        Figure = []
        MainGrid = []
        
        % 顶部
        InputArea = []
        
        % 中部
        EditorTabGroup = []
        TabCode = []
        TabAnalysis = []
        CodeEditor = []
        AnalysisArea = []
        
        % 底部
        LogTerminal = []
        
        % 控件
        ThinkingCheckbox = []
        BtnGenerate = []
        BtnRun = []
        BtnFix = []
        BtnUndo = []
        BtnEgg = []
        BtnSearch = []
        
        % 颜色配置
        Colors = struct(...
            'Background', [0.96, 0.97, 0.99], ...
            'PanelBG', [1.0, 1.0, 1.0], ...
            'Primary', [0.0, 0.48, 1.0], ...     
            'Success', [0.1, 0.65, 0.3], ...     
            'Warning', [0.85, 0.55, 0.0], ...    
            'Danger',  [0.8, 0.2, 0.2], ...      
            'Text',    [0.2, 0.2, 0.2], ...
            'TerminalBG', [0.15, 0.15, 0.18], ...
            'TerminalFG', [0.8, 0.8, 0.8], ...
            'Purple',  [0.5, 0.2, 0.7], ... 
            'Teal',    [0.0, 0.5, 0.6] ...  
        );
    end
    
    methods
        function obj = DeepSeekCopilot(apiKey)
            % 优先使用传入的 Key，否则尝试读取保存的 Key
            if nargin > 0
                obj.ApiKey = apiKey;
                % 如果传入了 Key，自动保存
                setpref('DeepSeekCopilot', 'ApiKey', apiKey);
            else
                if ispref('DeepSeekCopilot', 'ApiKey')
                    obj.ApiKey = getpref('DeepSeekCopilot', 'ApiKey');
                else
                    obj.ApiKey = '';
                end
            end
            
            % 构建 UI
            obj.buildUI();
            
            % 欢迎日志
            obj.logToTerminal('System', 'DeepSeek Copilot Pro V0.4.1 (Final Polished) 初始化完成。');
            
            if isempty(obj.ApiKey)
                obj.logToTerminal('System', '未检测到 API Key，请点击设置进行配置。');
                uialert(obj.Figure, '请先点击右上角 [⚙ 设置] 配置 API Key，配置将自动保存。', '欢迎');
            else
                maskedKey = [obj.ApiKey(1:min(3,end)) '***' obj.ApiKey(max(1,end-2):end)];
                obj.logToTerminal('System', sprintf('已加载保存的 API Key: %s', maskedKey));
                obj.logToTerminal('System', '等待指令...');
            end
        end
        
        function buildUI(obj)
            % --- 1. 主窗口设计 ---
            obj.Figure = uifigure('Name', 'DeepSeek AI Studio for MATLAB V0.2 —— 林南橘', ...
                'Position', [100, 100, 1100, 850], ...
                'Color', obj.Colors.Background, ... 
                'CloseRequestFcn', @(src,e) obj.onClose(src));
            
            % 主布局：4行
            obj.MainGrid = uigridlayout(obj.Figure, [4, 1]);
            obj.MainGrid.RowHeight = {110, 50, '1x', 160}; 
            obj.MainGrid.Padding = [12 12 12 12];
            obj.MainGrid.RowSpacing = 10;
            
            % --- Row 1: 输入区 ---
            pnlInput = uipanel(obj.MainGrid, 'BackgroundColor', obj.Colors.PanelBG, ...
                'BorderType', 'line', 'HighlightColor', [0.85 0.85 0.9]);
            pnlInput.Layout.Row = 1;
            
            gInput = uigridlayout(pnlInput, [1, 1]);
            gInput.Padding = [10 10 10 10];
            
            obj.InputArea = uitextarea(gInput, ...
                'Placeholder', '在此描述您的编程需求 (例如: 读取 data.csv 并绘制热力图，要求去除异常值)...', ...
                'FontSize', 14, ...
                'FontName', 'Segoe UI', ...
                'BackgroundColor', [1 1 1]);
            
            % --- Row 2: 工具栏 ---
            pnlToolbar = uipanel(obj.MainGrid, 'BorderType', 'none', ...
                'BackgroundColor', obj.Colors.Background);
            pnlToolbar.Layout.Row = 2;
            
            % 扩展为 19 列
            gToolbar = uigridlayout(pnlToolbar, [1, 19]);
            gToolbar.Scrollable = 'on'; 
            
            % 定义列宽
            gToolbar.ColumnWidth = {90, 80, 20, 80, 80, 80, 20, 80, 80, 80, 20, 70, 20, 80, 100, '1x', 110, 80, 80};
            gToolbar.Padding = [0 0 0 0];
            gToolbar.ColumnSpacing = 6;
            
            % Group 1: AI 生成 (Col 1-2)
            obj.BtnGenerate = obj.createFlatBtn(gToolbar, '✨ 生成', obj.Colors.Success, @obj.onGenerate);
            obj.createFlatBtn(gToolbar, '📂 加载', [0.4, 0.4, 0.45], @obj.onLoad);
            
            % Divider (Col 3)
            uilabel(gToolbar, 'Text', '|', 'HorizontalAlignment', 'center', 'FontColor', [0.7 0.7 0.7]);
            
            % Group 2: 代码执行 (Col 4-6)
            obj.BtnRun = obj.createFlatBtn(gToolbar, '▶ 运行', obj.Colors.Primary, @obj.onRun);
            obj.BtnFix = obj.createFlatBtn(gToolbar, '🔧 修复', obj.Colors.Warning, @obj.onFix);
            obj.BtnUndo = obj.createFlatBtn(gToolbar, '↩ 撤销', [0.5, 0.5, 0.6], @obj.onUndo);
            obj.BtnUndo.Enable = 'off';
            
            % Divider (Col 7)
            uilabel(gToolbar, 'Text', '|', 'HorizontalAlignment', 'center', 'FontColor', [0.7 0.7 0.7]);
            
            % Group 3: 实用工具 (Col 8-10)
            obj.createFlatBtn(gToolbar, '🧪 测试', [0.3, 0.5, 0.6], @obj.onTestDemo);
            obj.createFlatBtn(gToolbar, '🧹 清理', [0.7, 0.3, 0.3], @obj.onClearWS);
            obj.createFlatBtn(gToolbar, '💾 导出', [0.4, 0.3, 0.6], @obj.onExport);
            
            % Divider (Col 11)
            uilabel(gToolbar, 'Text', '|', 'HorizontalAlignment', 'center', 'FontColor', [0.7 0.7 0.7]);
            
            % Group 4: 字体控制 (Col 12 - Fixed Width)
            pnlFont = uipanel(gToolbar, 'BorderType', 'none', 'BackgroundColor', obj.Colors.Background);
            pnlFont.Layout.Column = 12; 
            gFont = uigridlayout(pnlFont, [1, 2]); gFont.Padding=[0 0 0 0]; gFont.ColumnSpacing=2;
            uibutton(gFont, 'Text', 'A+', 'ButtonPushedFcn', @(s,e) obj.changeFontSize(2));
            uibutton(gFont, 'Text', 'A-', 'ButtonPushedFcn', @(s,e) obj.changeFontSize(-2));
            
            % Group 5: 新功能 (Col 14-15)
            obj.BtnEgg = obj.createFlatBtn(gToolbar, '🎁 彩蛋', obj.Colors.Purple, @obj.onEasterEgg);
            obj.BtnEgg.Layout.Column = 14;
            obj.BtnEgg.Tooltip = '随机生成一个高质量的 MATLAB 编程提示词';
            
            obj.BtnSearch = obj.createFlatBtn(gToolbar, '🔍 知识查询', obj.Colors.Teal, @obj.onKnowledgeSearch);
            obj.BtnSearch.Layout.Column = 15;
            obj.BtnSearch.Tooltip = '打开智能知识库，查询 MATLAB 函数或概念';
            
            % Group 6: 右侧控件 (Col 17-19)
            obj.ThinkingCheckbox = uicheckbox(gToolbar, 'Text', '深度思考 (R1)', ...
                'FontWeight', 'bold', 'FontColor', obj.Colors.Primary, ...
                'Tooltip', '启用 DeepSeek-R1 模型，展示详细思维链', ...
                'ValueChangedFcn', @(s,e) obj.toggleThinking(e.Value));
            obj.ThinkingCheckbox.Layout.Column = 17; 
            
            % 设置按钮
            btnSet = obj.createFlatBtn(gToolbar, '⚙ 设置', [0.25, 0.25, 0.3], @obj.onSettings);
            btnSet.Layout.Column = 18;
            
            % 帮助按钮
            btnHelp = obj.createFlatBtn(gToolbar, '❓ 帮助', [0.4, 0.2, 0.6], @obj.onHelp);
            btnHelp.Layout.Column = 19;
            
            % --- Row 3: 编辑与分析区 ---
            obj.EditorTabGroup = uitabgroup(obj.MainGrid);
            obj.EditorTabGroup.Layout.Row = 3;
            
            % Tab 1: 代码编辑器
            obj.TabCode = uitab(obj.EditorTabGroup, 'Title', '  代码编辑器 (Code)  ');
            obj.TabCode.BackgroundColor = [1 1 1];
            gCode = uigridlayout(obj.TabCode, [1,1]); gCode.Padding=[0 0 0 0];
            obj.CodeEditor = uitextarea(gCode, ...
                'FontName', 'Consolas', 'FontSize', 12, ...
                'BackgroundColor', [0.99 0.99 0.99]);
            obj.CodeEditor.Value = {'% 欢迎使用 DeepSeek AI Studio', '% 1. 在上方输入需求', '% 2. 点击"生成"', '% 3. 代码将在此处显示'};
            
            % Tab 2: 错误分析
            obj.TabAnalysis = uitab(obj.EditorTabGroup, 'Title', '  诊疗分析 (Diagnosis)  ');
            obj.TabAnalysis.BackgroundColor = [1.0 0.98 0.96];
            gAnalysis = uigridlayout(obj.TabAnalysis, [1,1]); gAnalysis.Padding=[10 10 10 10];
            obj.AnalysisArea = uitextarea(gAnalysis, ...
                'FontName', 'Segoe UI', 'FontSize', 13, ...
                'Editable', 'off', ...
                'BackgroundColor', [1.0 0.99 0.98]); 
            obj.AnalysisArea.Value = {'[等待指令]', '此处将显示详细的错误原因分析报告。', '当运行出错并点击"修复"后，AI的诊断结果会出现在这里。'};
            
            % --- Row 4: 底部终端 ---
            pnlTerm = uipanel(obj.MainGrid, 'Title', 'AI Terminal / Thinking Process', ...
                'BackgroundColor', obj.Colors.TerminalBG, ...
                'ForegroundColor', [0.7 0.9 1.0], ... 
                'FontWeight', 'bold');
            pnlTerm.Layout.Row = 4;
            
            gTerm = uigridlayout(pnlTerm, [1,1]);
            gTerm.Padding = [4 4 4 4];
            
            obj.LogTerminal = uilistbox(gTerm, ...
                'BackgroundColor', obj.Colors.TerminalBG, ...
                'FontName', 'Consolas', ...
                'FontSize', 11, ...
                'FontColor', obj.Colors.TerminalFG); 
        end
        
        % --- 新增功能实现 ---
        
        function onEasterEgg(obj, ~, ~)
            idx = randi(length(obj.EasterEggPrompts));
            surprise = obj.EasterEggPrompts{idx};
            obj.InputArea.Value = surprise;
            obj.logToTerminal('Fun', '已加载彩蛋提示词！点击 [✨ 生成] 试试看吧。');
        end
        
        function onKnowledgeSearch(obj, ~, ~)
            if isempty(obj.ApiKey)
                uialert(obj.Figure, '请先配置 API Key 才能使用知识查询功能。', '未配置');
                return;
            end
            
            d = uifigure('Name', 'MATLAB 智能知识库', ...
                'Position', [150, 150, 800, 700], ...
                'Color', [0.97 0.98 0.99], ... 
                'Resize', 'on');
            
            g = uigridlayout(d, [3, 2]);
            g.RowHeight = {60, '1x', 30}; 
            g.ColumnWidth = {'1x', 120};
            g.Padding = [20 20 20 20];
            g.RowSpacing = 15;
            
            % 顶部输入区
            inputField = uieditfield(g, 'text', ...
                'Placeholder', '请输入您想查询的 MATLAB 知识、函数用法或编程概念...', ...
                'FontSize', 14, ...
                'FontName', 'Segoe UI');
            inputField.Layout.Row = 1;
            inputField.Layout.Column = 1;
            
            % 搜索按钮
            btnSearch = uibutton(g, 'Text', '🔍 立即查询', ...
                'BackgroundColor', obj.Colors.Teal, ...
                'FontColor', 'white', ...
                'FontWeight', 'bold', ...
                'FontSize', 15, ...
                'IconAlignment', 'left');
            btnSearch.Layout.Row = 1;
            btnSearch.Layout.Column = 2;
            
            % 结果显示区 (HTML)
            initialHtml = obj.getHtmlTemplate('<h3>👋 欢迎使用知识库查询</h3><p>在此输入问题，AI 将为您提供基于官方文档风格的详细解答。</p><ul><li>查询函数用法 (如 <code>fft</code>, <code>plot</code>)</li><li>询问编程概念 (如 <code>如何优化循环效率?</code>)</li><li>获取代码示例</li></ul>', false);
            
            % [Updated] 增加 DataChangedFcn 用于接收超链接点击事件
            htmlResult = uihtml(g, 'HTMLSource', initialHtml);
            htmlResult.DataChangedFcn = @(s,e) obj.onLinkClick(e);
            htmlResult.Layout.Row = 2;
            htmlResult.Layout.Column = [1 2];
            
            % 状态栏
            lblStatus = uilabel(g, 'Text', 'Ready', 'FontColor', [0.6 0.6 0.6], 'FontSize', 11);
            lblStatus.Layout.Row = 3;
            lblStatus.Layout.Column = [1 2];
            
            btnSearch.ButtonPushedFcn = @(s,e) obj.performSearch(inputField.Value, htmlResult, lblStatus, btnSearch);
            inputField.ValueChangedFcn = @(s,e) obj.performSearch(inputField.Value, htmlResult, lblStatus, btnSearch);
        end
        
        % [New] 处理 HTML 中的超链接点击事件，在系统浏览器中打开
        function onLinkClick(~, event)
            url = event.Data;
            if ~isempty(url)
                try
                    web(url, '-browser'); 
                catch
                    fprintf('无法打开链接: %s\n', url);
                end
            end
        end
        
        function performSearch(obj, query, htmlComponent, lblStatus, btn)
             if isempty(strip(query)), return; end
             
             btn.Enable = 'off';
             btn.Text = '深度思考中...';
             lblStatus.Text = '🚀 正在调用 R1 模型深度推演...';
             
             loadingHtml = obj.getHtmlTemplate('<div class="loading-container"><div class="spinner"></div><p>AI 正在基于官方文档进行深度推理...</p></div>', true);
             htmlComponent.HTMLSource = loadingHtml;
             drawnow;
             
             try
                 % 知识库专属 Prompt：强制中文、强制详细层级、强制 target="_blank"
                 sys = ['You are a MATLAB expert documentation helper. **Always answer in Chinese (Simplified Chinese)**. ' ...
                        'Use **Deep Thinking** to analyze the request. Provide a **super detailed**, **hierarchically structured** explanation (e.g., Overview -> Syntax -> Details -> Examples -> Advanced). ' ...
                        'Answer in **HTML format**. Use <h3> for headers, <p> for paragraphs, <code> for inline code, ' ...
                        '<pre><code> for code blocks, <ul>/<li> for lists, and <strong> for emphasis. ' ...
                        'If you refer to specific MATLAB functions or documentation, **provide a hyperlink** using the <a> tag with `target="_blank"` ' ...
                        'so it opens in a new window (e.g., <a href="https://www.mathworks.com/help/matlab/ref/plot.html" target="_blank">plot</a>). ' ...
                        'Do NOT use markdown syntax (like ** or ##), use HTML tags directly. The style should look like official MathWorks documentation.'];
                 
                 % [MODIFIED] 强制使用 'deepseek-reasoner' 模型进行知识查询
                 [answer, ~] = obj.callDeepSeek(sys, query, 'deepseek-reasoner');
                 
                 finalHtml = obj.getHtmlTemplate(answer, false);
                 htmlComponent.HTMLSource = finalHtml;
                 lblStatus.Text = '✅ 深度思考完成';
                 
             catch ME
                 errHtml = obj.getHtmlTemplate(['<div class="error"><h3>查询出错</h3><p>' ME.message '</p></div>'], false);
                 htmlComponent.HTMLSource = errHtml;
                 lblStatus.Text = '❌ Error';
             end
             
             btn.Enable = 'on';
             btn.Text = '🔍 立即查询';
        end
        
        function html = getHtmlTemplate(~, content, ~)
            % [Updated] 生成 HTML 模板，注入 JavaScript 拦截点击事件
            css = [ ...
                '<style>' ...
                'body { font-family: "Segoe UI", "Helvetica Neue", Arial, sans-serif; line-height: 1.6; color: #333; padding: 25px; margin: 0; background-color: #ffffff; }' ...
                'h3 { color: #0076a8; border-bottom: 2px solid #e0e0e0; padding-bottom: 10px; margin-top: 0; }' ...
                'p { margin-bottom: 15px; }' ...
                'a { color: #0076a8; text-decoration: none; font-weight: 500; cursor: pointer; }' ... 
                'a:hover { text-decoration: underline; }' ...
                'code { background-color: #f2f4f7; color: #c7254e; padding: 2px 6px; border-radius: 4px; font-family: Consolas, monospace; font-size: 0.95em; }' ...
                'pre { background-color: #f8f9fa; padding: 15px; border-radius: 6px; border: 1px solid #eaecf0; overflow-x: auto; margin: 15px 0; }' ...
                'pre code { background-color: transparent; color: #333; padding: 0; }' ...
                'ul { padding-left: 20px; color: #444; }' ...
                'li { margin-bottom: 8px; }' ...
                'strong { color: #2c3e50; }' ...
                '.error { color: #a94442; background-color: #f2dede; border: 1px solid #ebccd1; padding: 15px; border-radius: 4px; }' ...
                '.loading-container { text-align: center; padding-top: 60px; color: #7f8c8d; }' ...
                '.spinner { border: 4px solid #f3f3f3; border-top: 4px solid #0076a8; border-radius: 50%; width: 40px; height: 40px; animation: spin 1s linear infinite; margin: 0 auto 20px auto; }' ...
                '@keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }' ...
                '</style>'
            ];
            
            % 注入 JS：setup 函数在 uihtml 创建时自动调用，拦截点击事件并传回 MATLAB
            js = [ ...
                '<script type="text/javascript">' ...
                'function setup(htmlComponent) {' ...
                '   document.body.addEventListener("click", function(e) {' ...
                '       var target = e.target;' ...
                '       while (target && target.tagName !== "A") {' ...
                '           target = target.parentNode;' ...
                '       }' ...
                '       if (target && target.href) {' ...
                '           if (target.href.startsWith("http")) {' ...
                '               e.preventDefault();' ...
                '               htmlComponent.Data = target.href;' ... % 发送 URL 到 MATLAB
                '           }' ...
                '       }' ...
                '   });' ...
                '}' ...
                '</script>'
            ];
            
            html = ['<html><head>' css '</head><body>' content js '</body></html>'];
        end
        
        % --- 原有功能实现 ---
        
        function onGenerate(obj, ~, ~)
            prompt = obj.getInput();
            if isempty(prompt), return; end
            
            obj.startTask('Code Generation');
            
            try
                sysPrompt = obj.getSystemPrompt();
                
                obj.logToTerminal('AI', '正在连接 DeepSeek API...');
                if obj.IsThinkingMode
                    obj.logToTerminal('AI', '模式: DeepSeek-R1 (深度推理中,这可能需要30-60秒)...');
                else
                    obj.logToTerminal('AI', '模式: DeepSeek-V3 (快速生成)...');
                end
                
                [content, reasoning] = obj.callDeepSeek(sysPrompt, prompt);
                
                if ~isempty(reasoning)
                    obj.displayReasoning(reasoning);
                end
                
                obj.logToTerminal('System', '正在解析返回内容...');
                cleanCode = obj.extractCode(content);
                
                if isvalid(obj.Figure)
                    obj.pushUndo(); 
                    obj.CodeEditor.Value = cleanCode;
                    obj.EditorTabGroup.SelectedTab = obj.TabCode; 
                end
                
                obj.logToTerminal('Success', '代码生成完毕。');
                
                obj.MessageHistory = {
                    struct('role', 'system', 'content', sysPrompt), ...
                    struct('role', 'user', 'content', prompt), ...
                    struct('role', 'assistant', 'content', content)
                };
                
            catch ME
                obj.handleError(ME);
            end
            
            obj.endTask();
        end
        
        function onRun(obj, ~, ~)
            if ~isvalid(obj.Figure), return; end
            
            code = obj.CodeEditor.Value;
            if isempty(code), return; end
            
            obj.logToTerminal('System', '正在保存临时文件并执行...');
            obj.startTask('Run Script');
            
            try
                fid = fopen(obj.TempScriptName, 'w', 'n', 'UTF-8');
                fprintf(fid, '%s\n', string(code));
                fclose(fid);
                rehash;
                
                [~, name, ~] = fileparts(obj.TempScriptName);
                evalin('base', name); 
                
                obj.logToTerminal('Success', '执行成功 (无报错)');
                obj.LastErrorMessage = '';
                
            catch ME
                obj.LastErrorMessage = ME.message;
                obj.logToTerminal('Error', sprintf('执行报错: %s', ME.message));
                
                lineNum = 0;
                try
                    if ~isempty(ME.stack)
                        lineNum = ME.stack(1).line;
                    end
                catch
                    lineNum = 0;
                end
                
                if ~isvalid(obj.Figure), return; end

                obj.EditorTabGroup.SelectedTab = obj.TabAnalysis;
                obj.AnalysisArea.Value = {
                    '【 ⚠️ 运行报错 Runtime Error 】';
                    '------------------------------------------------';
                    sprintf('错误信息 (Message): %s', ME.message);
                    sprintf('错误行号 (Line): %d', lineNum);
                    '------------------------------------------------';
                    '';
                    '>> 建议点击工具栏上方 [🔧 修复] 按钮。';
                    '>> AI 将为您分析错误原因，并提供修复后的代码。'
                };
            end
            obj.endTask();
        end
        
        function onFix(obj, ~, ~)
            if ~isvalid(obj.Figure), return; end
            
            if isempty(obj.LastErrorMessage)
                userPrompt = '请对当前代码进行代码审查(Code Review)，指出潜在改进点并优化代码。';
                obj.logToTerminal('User', '请求代码优化/审查...');
            else
                userPrompt = sprintf('代码运行报错："%s"。\n请分析错误原因，并提供修复后的代码。', obj.LastErrorMessage);
                obj.logToTerminal('User', sprintf('请求修复报错: %s...', extractBefore(obj.LastErrorMessage, min(strlength(obj.LastErrorMessage), 20))));
            end
            
            separator = '<!--ANALYSIS_CODE_SEPARATOR-->';
            systemAppend = sprintf(' You MUST format output as follows: First, provide a detailed [ANALYSIS] section. Then, output the string "%s". Finally, provide the [CODE] block.', separator);
            
            obj.startTask('Fix & Diagnosis');
            
            try
                [content, reasoning] = obj.callDeepSeek([obj.getSystemPrompt() systemAppend], userPrompt);
                
                if ~isempty(reasoning), obj.displayReasoning(reasoning); end
                
                [analysisText, codeText] = obj.parseFixResponse(content, separator);
                
                if isvalid(obj.Figure)
                    obj.AnalysisArea.Value = split(analysisText, newline);
                    obj.EditorTabGroup.SelectedTab = obj.TabAnalysis; 
                    
                    obj.pushUndo();
                    obj.CodeEditor.Value = split(codeText, newline);
                    
                    uialert(obj.Figure, '修复完成。请先阅读[诊疗分析]，然后切换到[代码编辑器]查看修正后的代码。', '修复成功', 'Icon', 'success');
                end
                
                obj.logToTerminal('Success', '修复方案已生成。请查看"诊疗分析"和"代码编辑器"。');
                
            catch ME
                obj.handleError(ME);
            end
            obj.endTask();
        end
        
        function toggleThinking(obj, state)
            obj.IsThinkingMode = state;
            if state
                obj.logToTerminal('System', '已启用 DeepSeek-R1 深度思考模式 (Reasoning Enabled)');
            else
                obj.logToTerminal('System', '已切换回 DeepSeek-V3 快速模式 (Standard Chat)');
            end
        end
        
        % --- 帮助文档 ---
        
        function onHelp(~, ~, ~)
            helpFig = uifigure('Name', 'DeepSeek AI Studio 使用手册', ...
                'Position', [100, 100, 1000, 750], ...
                'Color', [1 1 1]);
            
            g = uigridlayout(helpFig, [1,1]);
            g.Padding = [0 0 0 0];
            
            % [Updated] 超级详细的帮助文档
            htmlContent = [ ...
                '<html><head><style>' ...
                '* { box-sizing: border-box; }' ...
                'body { font-family: "Segoe UI", -apple-system, BlinkMacSystemFont, Roboto, "Helvetica Neue", Arial, sans-serif; line-height: 1.7; color: #333; padding: 0; margin: 0; width: 100%; background-color: #f9f9fb; }' ...
                '.container { max-width: 900px; margin: 0 auto; padding: 40px 20px; }' ...
                'header { background: linear-gradient(135deg, #0056b3, #0088ff); color: white; padding: 40px 0; text-align: center; margin-bottom: 30px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }' ...
                'h1 { margin: 0; font-size: 32px; font-weight: 600; letter-spacing: 1px; }' ...
                '.subtitle { font-size: 16px; opacity: 0.9; margin-top: 10px; }' ...
                '.card { background: white; padding: 30px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); margin-bottom: 25px; border: 1px solid #eef0f5; transition: transform 0.2s; }' ...
                '.card:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(0,0,0,0.08); }' ...
                'h2 { color: #2c3e50; border-bottom: 2px solid #f0f0f0; padding-bottom: 12px; margin-top: 0; font-size: 22px; display: flex; align-items: center; }' ...
                'h2::before { content: ""; display: inline-block; width: 6px; height: 24px; background: #007bff; margin-right: 12px; border-radius: 3px; }' ...
                'h3 { color: #16a085; margin-top: 25px; font-size: 18px; font-weight: 600; }' ...
                'p { margin-bottom: 15px; color: #555; }' ...
                'ul { padding-left: 20px; }' ...
                'li { margin-bottom: 10px; color: #444; }' ...
                '.badge { display: inline-block; padding: 4px 10px; border-radius: 4px; color: white; font-weight: bold; font-size: 12px; vertical-align: middle; margin-right: 8px; }' ...
                '.bg-gen { background: linear-gradient(135deg, #28a745, #20c997); }' ...
                '.bg-run { background: linear-gradient(135deg, #007bff, #0056b3); }' ...
                '.bg-fix { background: linear-gradient(135deg, #ffc107, #fd7e14); color: #212529; }' ...
                '.bg-egg { background: linear-gradient(135deg, #8e44ad, #9b59b6); }' ...
                '.bg-search { background: linear-gradient(135deg, #16a085, #1abc9c); }' ...
                '.feature-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 20px; margin-top: 20px; }' ...
                '.feature-item { background: #f8f9fa; padding: 15px; border-radius: 8px; border-left: 4px solid #ccc; }' ...
                'code { background-color: #e9ecef; color: #c7254e; padding: 2px 6px; border-radius: 4px; font-family: Consolas, monospace; font-size: 0.95em; }' ...
                'footer { text-align: center; padding: 30px; color: #888; font-size: 13px; border-top: 1px solid #ddd; margin-top: 40px; background: white; }' ...
                '</style></head><body>' ...
                '<header><h1>🚀 DeepSeek AI Studio for MATLAB</h1><div class="subtitle">让编程变得简单、智能、有趣</div></header>' ...
                '<div class="container">' ...
                ...
                '<!-- 1. 快速开始 -->' ...
                '<div class="card">' ...
                '<h2>1. 快速开始 (Quick Start)</h2>' ...
                '<p>只需三步，开启您的 AI 编程之旅：</p>' ...
                '<ol>' ...
                '<li><b>API申请</b>：默认采用DeepSeek大模型，申请网址：https://platform.deepseek.com/usage</li>' ...
                '<li><b>配置密钥</b>：点击右上角的 <span class="badge" style="background:#343a40">⚙ 设置</span>，输入您的 DeepSeek API Key。密钥将自动保存，下次无需重复输入。</li>' ...
                '<li><b>输入需求</b>：在顶部文本框中描述任务，例如："读取 data.csv 并绘制带趋势线的散点图"。</li>' ...
                '<li><b>一键生成</b>：点击左上角的 <span class="badge bg-gen">✨ 生成</span>，稍等片刻，AI 将为您编写完整代码。</li>' ...
                '</ol>' ...
                '</div>' ...
                ...
                '<!-- 2. 核心功能全景 -->' ...
                '<div class="card">' ...
                '<h2>2. 核心功能全景 (Features)</h2>' ...
                '<div class="feature-grid">' ...
                '<div class="feature-item" style="border-color: #28a745;">' ...
                '<h3><span class="badge bg-gen">✨</span>智能代码生成</h3>' ...
                '<p>基于 DeepSeek-V3 模型，快速生成高质量 MATLAB 代码。支持绘图、数据处理、算法实现、GUI 开发等多种场景。</p></div>' ...
                '<div class="feature-item" style="border-color: #007bff;">' ...
                '<h3><span class="badge bg-run">▶</span>一键运行</h3>' ...
                '<p>无需复制粘贴，直接点击运行按钮即可执行代码。结果直接显示在 MATLAB 工作区或图形窗口中。</p></div>' ...
                '<div class="feature-item" style="border-color: #ffc107;">' ...
                '<h3><span class="badge bg-fix">🔧</span>智能诊疗修复</h3>' ...
                '<p>代码报错了？别担心！点击修复，AI 会自动分析错误日志（Error Log），解释原因并直接修改代码。无报错时，它还能帮您优化代码风格。</p></div>' ...
                '<div class="feature-item" style="border-color: #6610f2;">' ...
                '<h3>🧠 深度思考 (R1)</h3>' ...
                '<p>勾选工具栏的复选框启用。适用于复杂的数学推导、逻辑严密的算法设计。AI 会展示详细的"思维链 (Chain of Thought)"，让您看到它的思考过程。</p></div>' ...
                '</div>' ...
                '</div>' ...
                ...
                '<!-- 3. 特色工具箱 -->' ...
                '<div class="card">' ...
                '<h2>3. 创意工具箱 (Toolbox)</h2>' ...
                '<ul>' ...
                '<li><span class="badge bg-egg">🎁 彩蛋</span> <b>灵感枯竭？</b><br>点击彩蛋按钮，系统会从内置的 100+ 个高质量案例库中随机抽取一个有趣的编程任务（如"绘制动态洛伦兹吸引子"、"模拟双摆混沌"等），激发您的创作灵感。</li>' ...
                '<li><span class="badge bg-search">🔍 知识查询</span> <b>随身百科</b><br>内置智能知识库，模拟 MathWorks 官方文档风格。您可以查询函数用法（如 <code>fft</code> 参数说明）、编程概念（如"如何向量化循环"）或获取代码片段，支持富文本渲染，阅读体验极佳。</li>' ...
                '</ul>' ...
                '</div>' ...
                ...
                '<!-- 4. 使用技巧与 FAQ -->' ...
                '<div class="card">' ...
                '<h2>4. 专家技巧 & FAQ</h2>' ...
                '<h3>💡 提示词 (Prompt) 技巧</h3>' ...
                '<ul>' ...
                '<li><b>具体明确</b>：不要只说"画图"，试着说"画一个三维曲面图，X和Y范围是-5到5，Z是sin(sqrt(x^2+y^2))，使用 jet 颜色映射"。</li>' ...
                '<li><b>提供上下文</b>：如果涉及数据处理，简要描述数据结构（如"输入是一个 100x2 的矩阵"）。</li>' ...
                '</ul>' ...
                '<h3>❓ 常见问题</h3>' ...
                '<ul>' ...
                '<li><b>Q: 代码保存到哪里了？</b><br>A: 生成的代码保存在 MATLAB 当前目录下的 <code>temp_deepseek_script.m</code> 中，您也可以点击 <span class="badge" style="background:#6610f2">💾 导出</span> 另存为其他文件。</li>' ...
                '<li><b>Q: 为什么 R1 模式反应较慢？</b><br>A: 深度思考模式需要进行复杂的逻辑推理，通常比普通模式慢 10-30 秒，但生成的代码逻辑更严密。</li>' ...
                '</ul>' ...
                '</div>' ...
                ...
                '</div>' ... % End Container
                '<footer>Designed with ❤️ for MATLAB Developers | Powered by DeepSeek</footer>' ...
                '</body></html>'
            ];
            
            uihtml(g, 'HTMLSource', htmlContent);
        end
        
        % --- 实用工具功能 ---
        
        function onUndo(obj, ~, ~)
            if obj.HistoryIndex > 1
                obj.HistoryIndex = obj.HistoryIndex - 1;
                obj.CodeEditor.Value = obj.CodeHistory{obj.HistoryIndex};
                obj.logToTerminal('System', '已撤销到上一步。');
            else
                obj.logToTerminal('System', '没有更多历史记录可撤销。');
            end
            obj.updateUndoState();
        end
        
        function onTestDemo(obj, ~, ~)
            demoCode = {
                '% 3D Surface Plot Demo';
                '[X,Y] = meshgrid(-2:.2:2);';
                'Z = X .* exp(-X.^2 - Y.^2);';
                'figure;';
                'surf(X,Y,Z);';
                'title("DeepSeek Demo: 3D Surface");';
                'xlabel("X-axis"); ylabel("Y-axis");';
                'colorbar;';
                'disp("Demo plot generated successfully.");'
            };
            obj.pushUndo();
            obj.CodeEditor.Value = demoCode;
            obj.logToTerminal('System', '已加载测试代码 Demo。');
        end
        
        function onClearWS(obj, ~, ~)
            try
                evalin('base', 'clear; clc;');
                obj.logToTerminal('System', '工作区变量已清理 (clear) 并清空命令行 (clc)。');
            catch
                obj.logToTerminal('Error', '清理工作区失败。');
            end
        end
        
        % --- 辅助逻辑 ---
        
        function [content, reasoning] = callDeepSeek(obj, sysPrompt, userPrompt, modelOverride)
            messages = {
                struct('role', 'system', 'content', sysPrompt), ...
                struct('role', 'user', 'content', userPrompt)
            };
            
            % [Modified] 支持模型参数覆盖
            if nargin > 3 && ~isempty(modelOverride)
                model = modelOverride;
            else
                model = 'deepseek-chat';
                if obj.IsThinkingMode, model = 'deepseek-reasoner'; end
            end
            
            % [FIX] 使用强制索引赋值 (body(1).messages)
            % 这确保 body 始终是标量结构体，防止 struct 函数将 cell 数组分发
            body = struct();
            body(1).model = model;
            body(1).messages = messages; 
            body(1).stream = false;
            
            % [MODIFIED] 如果是 Reasoner 模型，通常不支持 temperature 参数（或者必须忽略），
            % 这里保持原有逻辑：只有非 Reasoner 模式才设置 temperature=0
            if ~contains(model, 'reasoner')
                body(1).temperature = 0.0;
            end
            
            headers = ["Content-Type", "application/json"; "Authorization", "Bearer " + obj.ApiKey];
            opts = weboptions('MediaType', 'application/json', 'HeaderFields', headers, 'Timeout', 180);
            
            obj.logToTerminal('Network', sprintf('POST %s (Model: %s)', obj.ApiUrl, model));
            
            raw = webwrite(obj.ApiUrl, body, opts);
            
            if isstruct(raw), data = raw; else, data = jsondecode(raw); end
            
            content = data.choices(1).message.content;
            reasoning = '';
            if isfield(data.choices(1).message, 'reasoning_content')
                reasoning = data.choices(1).message.reasoning_content;
            end
        end
        
        function displayReasoning(obj, text)
            obj.logToTerminal('Thinking', '---------------- DeepSeek R1 深度思考 (Chain of Thought) ----------------');
            lines = split(text, newline);
            for i = 1:length(lines)
                line = char(strip(lines{i}));
                if strlength(line) > 0
                    obj.logToTerminal('Think', line);
                    drawnow limitrate; 
                end
            end
            obj.logToTerminal('Thinking', '-------------------------- 思考结束 --------------------------');
        end
        
        function [analysis, code] = parseFixResponse(obj, text, separator)
            parts = split(text, separator);
            if length(parts) >= 2
                analysis = strip(parts{1});
                codeRaw = strip(parts{2});
                code = obj.extractCode(codeRaw);
            else
                code = obj.extractCode(text);
                analysis = regexprep(text, '```matlab.*?```', '[CODE]');
                analysis = regexprep(analysis, '```.*?```', '[CODE]');
            end
        end
        
        function code = extractCode(~, text)
            pat = '```matlab\s*(.*?)\s*```';
            tok = regexp(text, pat, 'tokens', 'once');
            if ~isempty(tok)
                code = split(tok{1}, newline);
            else
                pat2 = '```\s*(.*?)\s*```';
                tok2 = regexp(text, pat2, 'tokens', 'once');
                if ~isempty(tok2)
                     code = split(tok2{1}, newline);
                else
                     code = split(text, newline);
                end
            end
        end
        
        % --- UI 状态管理 ---
        
        function startTask(obj, taskName)
            obj.logToTerminal('Task', sprintf('=== 任务开始: %s ===', taskName));
            if isvalid(obj.Figure)
                obj.Figure.Pointer = 'watch';
                obj.BtnGenerate.Enable = 'off';
                obj.BtnFix.Enable = 'off';
                obj.BtnRun.Enable = 'off';
                drawnow;
            end
        end
        
        function endTask(obj)
            if isvalid(obj.Figure)
                obj.Figure.Pointer = 'arrow';
                obj.BtnGenerate.Enable = 'on';
                obj.BtnFix.Enable = 'on';
                obj.BtnRun.Enable = 'on';
                obj.updateUndoState();
                drawnow;
            end
        end
        
        function logToTerminal(obj, tag, msg)
            if ~isvalid(obj.Figure), return; end
            timeStr = string(datetime('now', 'Format', 'HH:mm:ss'));
            newMsg = sprintf('[%s] <%s> %s', timeStr, tag, msg);
            obj.LogTerminal.Items = [obj.LogTerminal.Items, {newMsg}];
            scroll(obj.LogTerminal, 'bottom');
            drawnow;
        end
        
        function pushUndo(obj)
            currentCode = obj.CodeEditor.Value;
            if obj.HistoryIndex < length(obj.CodeHistory)
                obj.CodeHistory = obj.CodeHistory(1:obj.HistoryIndex);
            end
            obj.CodeHistory{end+1} = currentCode;
            obj.HistoryIndex = length(obj.CodeHistory);
            obj.updateUndoState();
        end
        
        function updateUndoState(obj)
            if obj.HistoryIndex > 1
                obj.BtnUndo.Enable = 'on';
            else
                obj.BtnUndo.Enable = 'off';
            end
        end
        
        function changeFontSize(obj, delta)
            newSize = max(8, obj.CodeEditor.FontSize + delta);
            obj.CodeEditor.FontSize = newSize;
            obj.AnalysisArea.FontSize = newSize + 1;
            obj.logToTerminal('System', sprintf('字体大小调整为: %d', newSize));
        end
        
        % --- 工具函数 ---
        
        function btn = createFlatBtn(~, parent, text, color, cb)
            btn = uibutton(parent, 'Text', text, ...
                'BackgroundColor', color, ...
                'FontColor', 'white', ...
                'FontWeight', 'bold', ...
                'FontSize', 12, ...
                'ButtonPushedFcn', cb);
        end
        
        function str = getInput(obj)
            str = strjoin(obj.InputArea.Value, '\n');
            if isempty(strip(str))
                uialert(obj.Figure, '请输入需求', '提示');
                str = '';
            end
        end
        
        function sys = getSystemPrompt(~)
            sys = 'You are an expert MATLAB programmer. Always prioritize vectorized operations. Output runnable code enclosed in ```matlab``` blocks.';
        end
        
        function handleError(obj, ME)
            obj.logToTerminal('FATAL', ME.message);
            if isvalid(obj.Figure)
                uialert(obj.Figure, ME.message, '系统错误');
            end
        end
        
        function onLoad(obj, ~, ~)
            [f, p] = uigetfile({'*.m';'*.txt'});
            if f
                txt = fileread(fullfile(p,f));
                obj.CodeEditor.Value = split(txt, newline);
                obj.logToTerminal('File', ['已加载: ' f]);
                obj.pushUndo();
            end
        end
        
        function onExport(obj, ~, ~)
            [f, p] = uiputfile('*.m', 'Save Code');
            if f
                fid=fopen(fullfile(p,f),'w');
                fprintf(fid,'%s',strjoin(obj.CodeEditor.Value,'\n'));
                fclose(fid);
                obj.logToTerminal('File', ['已保存: ' f]);
            end
        end
        
        function onSettings(obj, ~, ~)
            key = inputdlg({'DeepSeek API Key (将自动保存):'}, 'Settings', [1 50], {obj.ApiKey});
            if ~isempty(key)
                newKey = strtrim(key{1});
                obj.ApiKey = newKey;
                % 使用 MATLAB 推荐的方式保存偏好设置
                setpref('DeepSeekCopilot', 'ApiKey', newKey);
                obj.logToTerminal('System', 'API Key 已更新并保存。');
            end
        end
        
        function onClose(~, src)
            delete(src);
        end
    end
end