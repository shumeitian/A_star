% 罗马尼亚地图A*算法实现（含路径可视化）
clear; clc; close all;

%% 1. 定义基础数据
% 城市名称与索引映射
cities = {
    'Arad', 'Bucharest', 'Craiova', 'Dobreta', 'Eforie', ...
    'Fagaras', 'Giurgiu', 'Hirsova', 'Iasi', 'Lugoj', ...
    'Mehadia', 'Neamt', 'Oradea', 'Pitesti', 'Rimnicu Vilcea', ...
    'Sibiu', 'Timisoara', 'Urziceni', 'Vaslui', 'Zerind'
};
num_cities = length(cities);

% 启发式函数h(n)：各城市到Bucharest的直线距离
h = [366, 0, 160, 242, 161, 178, 77, 151, 226, 244, ...
     241, 234, 380, 98, 193, 253, 329, 80, 199, 374];

% 城市坐标 (x, y) - 为可视化目的模拟的地理布局
coords = [
    50, 450;   % 1. Arad
    450, 100;  % 2. Bucharest
    250, 50;   % 3. Craiova
    100, 20;   % 4. Dobreta
    550, 20;   % 5. Eforie
    350, 300;  % 6. Fagaras
    450, 20;   % 7. Giurgiu
    520, 120;  % 8. Hirsova
    550, 400;  % 9. Iasi
    80, 200;   % 10. Lugoj
    90, 100;   % 11. Mehadia
    530, 480;  % 12. Neamt
    80, 520;   % 13. Oradea
    320, 150;  % 14. Pitesti
    250, 250;  % 15. Rimnicu Vilcea
    200, 400;  % 16. Sibiu
    20, 300;   % 17. Timisoara
    480, 180;  % 18. Urziceni
    520, 300;  % 19. Vaslui
    100, 500;  % 20. Zerind
];

% 构建无向图邻接矩阵（存储城市间公路距离）
adj = zeros(num_cities, num_cities);
% 填入所有边的距离（严格对应图中数值）
adj(1,20) = 75;  adj(20,1) = 75;   % Arad-Zerind
adj(1,16) = 140; adj(16,1) = 140;  % Arad-Sibiu
adj(1,17) = 118; adj(17,1) = 118;  % Arad-Timisoara
adj(20,13) = 71; adj(13,20) = 71;  % Zerind-Oradea
adj(13,16) = 151;adj(16,13) = 151; % Oradea-Sibiu
adj(16,6) = 99;  adj(6,16) = 99;   % Sibiu-Fagaras
adj(16,15) = 80; adj(15,16) = 80;  % Sibiu-Rimnicu Vilcea
adj(17,10) = 111;adj(10,17) = 111; % Timisoara-Lugoj
adj(10,11) = 70; adj(11,10) = 70;  % Lugoj-Mehadia
adj(11,4) = 75;  adj(4,11) = 75;   % Mehadia-Dobreta
adj(4,3) = 120;  adj(3,4) = 120;   % Dobreta-Craiova
adj(15,14) = 97; adj(14,15) = 97;  % Rimnicu Vilcea-Pitesti
adj(15,3) = 146; adj(3,15) = 146;  % Rimnicu Vilcea-Craiova
adj(3,14) = 138; adj(14,3) = 138;  % Craiova-Pitesti
adj(6,2) = 211;  adj(2,6) = 211;   % Fagaras-Bucharest
adj(14,2) = 101; adj(2,14) = 101;  % Pitesti-Bucharest
adj(2,7) = 90;   adj(7,2) = 90;    % Bucharest-Giurgiu
adj(2,18) = 85;  adj(18,2) = 85;   % Bucharest-Urziceni
adj(18,8) = 98;  adj(8,18) = 98;   % Urziceni-Hirsova
adj(18,19) = 142;adj(19,18) = 142; % Urziceni-Vaslui
adj(8,5) = 86;   adj(5,8) = 86;    % Hirsova-Eforie
adj(19,9) = 92;  adj(9,19) = 92;   % Vaslui-Iasi
adj(9,12) = 87;  adj(12,9) = 87;   % Iasi-Neamt

%% 2. 设置起点和终点
start_name = 'Arad';
goal_name = 'Bucharest';
start_idx = find(strcmp(cities, start_name));
goal_idx = find(strcmp(cities, goal_name));

%% 3. 调用A*算法
[path_indices, total_cost] = A_star_algorithm(start_idx, goal_idx, adj, h);

%% 4. 输出结果
if isempty(path_indices)
    fprintf('未找到从 %s 到 %s 的路径！\n', start_name, goal_name);
else
    fprintf('=== A*算法寻路结果 ===\n');
    fprintf('起点：%s\n终点：%s\n', start_name, goal_name);
    fprintf('最优路径：');
    for i = 1:length(path_indices)
        fprintf('%s', cities{path_indices(i)});
        if i < length(path_indices)
            fprintf(' → ');
        end
    end
    fprintf('\n总路径代价：%d km\n', total_cost);
end

%% 5. 路径可视化
figure('Name', '罗马尼亚地图A*算法路径规划', 'Color', 'w');
hold on; axis equal; grid off;
axis([-20 600 -20 550]); % 设置坐标范围
title(['A*算法最优路径 (总代价: ', num2str(total_cost), ' km)'], 'FontSize', 14, 'FontWeight', 'bold');
xlabel('地理坐标 X (模拟)'); ylabel('地理坐标 Y (模拟)');

% --- 绘制所有公路连接 (灰色细线) ---
for i = 1:num_cities
    for j = i+1:num_cities
        if adj(i,j) > 0
            plot([coords(i,1), coords(j,1)], [coords(i,2), coords(j,2)], 'Color', [0.7 0.7 0.7], 'LineWidth', 1.5);
        end
    end
end

% --- 绘制所有城市节点 (黑色方块) ---
plot(coords(:,1), coords(:,2), 's', 'MarkerSize', 8, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');

% --- 高亮绘制最优路径 (红色粗线 + 红色节点) ---
if ~isempty(path_indices)
    path_coords = coords(path_indices, :);
    % 绘制路径边
    plot(path_coords(:,1), path_coords(:,2), 'r-', 'LineWidth', 3);
    % 绘制路径节点
    plot(path_coords(:,1), path_coords(:,2), 's', 'MarkerSize', 10, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'r');
    % 特别标记起点和终点
    plot(coords(start_idx,1), coords(start_idx,2), 's', 'MarkerSize', 12, 'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'g');
    plot(coords(goal_idx,1), coords(goal_idx,2), 's', 'MarkerSize', 12, 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'b');
end

% --- 添加城市名称标签 ---
for i = 1:num_cities
    text(coords(i,1)+10, coords(i,2)+10, cities{i}, 'FontSize', 9, 'FontWeight', 'bold');
end

% --- 添加图例 ---
if ~isempty(path_indices)
    legend({'公路网络', '城市节点', '最优路径', '路径节点', '起点 (Arad)', '终点 (Bucharest)'}, ...
           'Location', 'bestoutside', 'FontSize', 10);
end

hold off;