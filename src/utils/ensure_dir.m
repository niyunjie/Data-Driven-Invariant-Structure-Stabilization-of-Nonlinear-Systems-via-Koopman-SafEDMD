function ensure_dir(path)
%ENSURE_DIR Create directory if it does not already exist.

if ~exist(path, "dir")
    mkdir(path);
end
end
