%% ============================================================
%      COMPLETE CHACHA20 IMPLEMENTATION (ONE FILE VERSION)
% =============================================================

clc; clear; close all;

%% ------------------------------------------------------------
% ROTATE LEFT (replacement for bitrotateLeft)
%% ------------------------------------------------------------
function out = rotate_left(x, n)
    x = uint32(x);
    out = bitor(bitshift(x, n), bitshift(x, n-32));
end

%% ------------------------------------------------------------
% QUARTER ROUND FUNCTION
%% ------------------------------------------------------------
function out = quarter_round(y)
    a = y(1); b = y(2); c = y(3); d = y(4);

    a = mod(a + b, 2^32);
    d = bitxor(d, a);
    d = rotate_left(d, 16);

    c = mod(c + d, 2^32);
    b = bitxor(b, c);
    b = rotate_left(b, 12);

    a = mod(a + b, 2^32);
    d = bitxor(d, a);
    d = rotate_left(d, 8);

    c = mod(c + d, 2^32);
    b = bitxor(b, c);
    b = rotate_left(b, 7);

    out = [a b c d];
end

%% ------------------------------------------------------------
% CHACHA20 BLOCK FUNCTION
%% ------------------------------------------------------------
function block = chacha20_block(key, counter, nonce)

    % Constants
    const = uint32([ ...
        hex2dec('61707865'), ... % "expa"
        hex2dec('3320646e'), ... % "nd 3"
        hex2dec('79622d32'), ... % "2-by"
        hex2dec('6b206574')]);   % "te k"

    key = reshape(typecast(uint8(key), 'uint32'), 1, []);
    nonce = reshape(typecast(uint8(nonce), 'uint32'), 1, []);

    state = [ ...
        const, ...
        key, ...
        uint32(counter), ...
        nonce ...
    ];

    working = state;

    % 20 rounds = 10 double rounds
    for i = 1:10
        % Column rounds
        working([1 5 9 13]) = quarter_round(working([1 5 9 13]));
        working([2 6 10 14]) = quarter_round(working([2 6 10 14]));
        working([3 7 11 15]) = quarter_round(working([3 7 11 15]));
        working([4 8 12 16]) = quarter_round(working([4 8 12 16]));

        % Diagonal rounds
        working([1 6 11 16]) = quarter_round(working([1 6 11 16]));
        working([2 7 12 13]) = quarter_round(working([2 7 12 13]));
        working([3 8 9 14]) = quarter_round(working([3 8 9 14]));
        working([4 5 10 15]) = quarter_round(working([4 5 10 15]));
    end

    block = mod(working + state, 2^32);
    block = typecast(uint32(block), 'uint8');
end

%% ------------------------------------------------------------
% CHACHA20 ENCRYPT (STREAM CIPHER)
%% ------------------------------------------------------------
function ciphertext = chacha20_encrypt(key, counter, nonce, plaintext)

    plaintext = uint8(plaintext);
    ciphertext = zeros(size(plaintext), 'uint8');

    num_blocks = ceil(length(plaintext) / 64);

    for i = 1:num_blocks
        keystream = chacha20_block(key, counter + (i - 1), nonce);

        idx = (1:64) + (i - 1) * 64;
        idx(idx > length(plaintext)) = [];

        ciphertext(idx) = bitxor(plaintext(idx), keystream(1:length(idx)));
    end
end

%% ============================================================
%                 TEST / DEMONSTRATION
% ============================================================

key = uint8(zeros(1, 32));     % 256-bit key
nonce = uint8(zeros(1, 12));   % 96-bit nonce
counter = 1;

plaintext = 'ChaCha20 Working Perfectly in MATLAB!';
ciphertext = chacha20_encrypt(key, counter, nonce, plaintext)


decrypted = char(chacha20_encrypt(key, counter, nonce, ciphertext))

disp("Done!")