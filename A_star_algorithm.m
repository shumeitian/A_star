function [path, total_cost] = A_star_algorithm(start_idx, goal_idx, adj, h)
    num_nodes = size(adj, 1);
    
    %% 初始化节点信息
    g = Inf(num_nodes, 1);  % 从起点到当前节点的实际代价
    f = Inf(num_nodes, 1);  % 估价函数 f = g + h
    parent = zeros(num_nodes, 1);  % 父节点索引（用于回溯路径）
    
    % 起点初始化
    g(start_idx) = 0;
    f(start_idx) = g(start_idx) + h(start_idx);
    
    % 开放列表（待考察节点）和关闭列表（已考察节点）
    open_list = false(num_nodes, 1);
    closed_list = false(num_nodes, 1);
    open_list(start_idx) = true;
    
    %% 主循环
    while any(open_list)
        % 选择开放列表中f值最小的节点作为当前节点
        f_open = f;
        f_open(~open_list) = Inf;  % 排除不在开放列表的节点
        [~, current_idx] = min(f_open);
        
        % 到达终点，回溯路径
        if current_idx == goal_idx
            path = [];
            while current_idx ~= 0
                path = [current_idx, path];
                current_idx = parent(current_idx);
            end
            total_cost = g(goal_idx);
            return;
        end
        
        % 将当前节点从开放列表移到关闭列表
        open_list(current_idx) = false;
        closed_list(current_idx) = true;
        
        % 遍历当前节点的所有邻居
        neighbors = find(adj(current_idx, :) > 0);
        for i = 1:length(neighbors)
            neighbor_idx = neighbors(i);
            
            % 跳过已考察的节点
            if closed_list(neighbor_idx)
                continue;
            end
            
            % 计算经过当前节点到邻居的临时g值
            tentative_g = g(current_idx) + adj(current_idx, neighbor_idx);
            
            % 如果找到更优路径，更新节点信息
            if tentative_g < g(neighbor_idx)
                parent(neighbor_idx) = current_idx;
                g(neighbor_idx) = tentative_g;
                f(neighbor_idx) = g(neighbor_idx) + h(neighbor_idx);
                
                % 将邻居加入开放列表（如果不在）
                if ~open_list(neighbor_idx)
                    open_list(neighbor_idx) = true;
                end
            end
        end
    end
    
    % 开放列表为空，无路径
    path = [];
    total_cost = Inf;
end