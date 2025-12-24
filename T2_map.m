% reading the given data
load('t2_data.mat');
% given TE values for different slices
TE = [20, 38, 52, 76];
% Initializing T2 map matrix
T2_map_linear = zeros(size(slice1));
% Loop through each voxel and solve for S0 and T2 using linear least squares
for i = 1:size(slice1, 1)
    for j = 1:size(slice1, 2)
        % making matrix A for linear least squares
        A = [ones(4, 1), -TE'];
        % constructing the observed signal vector
        S = [slice1(i, j); slice2(i, j); slice3(i, j); slice4(i, j)];
        % solving using linear least squares
        x = A\S;
        % storing T2 value in T2 map matrix
        T2_map_linear(i, j) = -1 / x(2);
    end
end
% visualizing T2 map using colormap jet
figure(1);
colormap(jet);
imagesc(T2_map_linear);
colorbar;
title('T2-map (Linear Least Squares)');
% Initial values for Gauss Newton iterations
initial_T2 = 10 * ones(size(slice1));
initial_S0 = mean(cat(3, slice1, slice2, slice3, slice4), 3);
% Initializing T2 map matrix for nonlinear least squares
T2_map_nonlinear = zeros(size(slice1));
% Gauss Newton iterations
for i = 1:size(slice1, 1)
    for j = 1:size(slice1, 2)
        % construct the observed signal vector
        S = [slice1(i, j); slice2(i, j); slice3(i, j); slice4(i, j)];
        % making a function for Gauss Newton
        fun = @(x) x(1) * exp(-TE' / x(2)) - S;
        % solving for parameters using Gauss Newton
        x = lsqnonlin(fun, [initial_S0(i, j); initial_T2(i, j)], [], [], optimset('Display','off'));
        % store T2 values in T2 map matrix
        T2_map_nonlinear(i, j) = x(2);
    end
end
% figure for T2 map using colormap jet
figure(2);
colormap(jet);
imagesc(T2_map_nonlinear);
colorbar;
title('T2-map (Nonlinear Least Squares - Gauss Newton)');
% figure for both T2 maps for comparison
figure(3);
subplot(1, 2, 1);
colormap(jet);
imagesc(T2_map_linear);
colorbar;
title('T2-map (Linear Least Squares)');
subplot(1, 2, 2);
colormap(jet);
imagesc(T2_map_nonlinear);
colorbar;
title('T2-map (Nonlinear Least Squares - Gauss Newton)');
% using grayscale
figure(4);
subplot(1, 2, 1);
imagesc(T2_map_linear);
% linear least square
title('Linear Least Squares T2-map');
colormap gray; 
colorbar; 
% nonlinear least squares
subplot(1, 2, 2);
imagesc(T2_map_nonlinear);
title('Nonlinear Least Squares T2-map');
colormap gray; 
colorbar; 