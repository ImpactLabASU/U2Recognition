function [A, B, C, D] = era_custom(Y, U, s, m, n)

% Inputs:
% Y: Output data matrix
% U: Input data matrix
% s: Number of block rows
% m: Number of inputs
% n: Number of outputs

% Outputs:
% A: State matrix
% B: Input matrix
% C: Output matrix
% D: Feedthrough matrix

% Compute the Hankel matrices
Yp = hankel_matrix(Y, s);
Up = hankel_matrix(U, s);

% Compute the singular value decomposition
[U1, S1, V1] = svd(Yp, 'econ');
S1 = S1(1:s, 1:s);
U1 = U1(:, 1:s);
V1 = V1(:, 1:s);

% Identify the system matrices
A = S1 \ (U1' * Yp(:, s+1:end)) * V1 * S1';
B = U1(:, 1:m);
C = U(:, 1:n);
D = Y(:, 1:m) - C * B;

end

function H = hankel_matrix(X, s)
% Construct the Hankel matrix from the input data
[m, n] = size(X);
H = [];
for i = 1:s
    H = [H; X(:, i:n-s+i)];
end
end
