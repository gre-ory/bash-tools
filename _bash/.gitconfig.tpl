[include]
    path = ~/_git/bash-tools/_bash/.gitconfig

[user]
        name = Gregory VALIGIANI
        email = gregory.valigiani@amadeus.com

[color]
        ui = auto

[color]
        decorate = short

[credential]
        helper = store

[push]
        default = simple

[url "git@github.com:"]
        insteadof = https://github.com/

[filter "lfs"]
        clean = git-lfs clean -- %f
        smudge = git-lfs smudge -- %f
        process = git-lfs filter-process
        required = true

[core]
        editor = vim