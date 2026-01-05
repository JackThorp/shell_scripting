#!/bin/zsh 

# This is the more idiomatic ZSH way to do it
for file in "$1"/**/*(N.); do
    # Why are quotes required outside of [[ but not inside?
    # Quotes stop word splitting and filename globbing... 
    # A variable could contain spaces, tabs etc. Usually we want to pass all of this as one 
    # argument and not split it into multiple arguments. That is why quotes are required. 
    # Inside [[ we are executing a shell keyword and not a command. Here word splitting and 
    # globbing is *already* disabled. So it is safe to do $1 without quotes. It will always be
    # treated as one value. 
    [[ ! -s $file ]] && echo "deleting $file" && rm "$file"
done

# See below for the more programmatic and fine grain controlled approach...
function process_empty_file {
    local file = $1

    if [[ -f $file && ! -s $file ]]; then
        echo "deleting $file"
        rm "$file"
        # mv "$file" "${file:r}-empty.${file:e}"
    fi
}

function process_directory {
    local dir = $1

    if [[ ! -d $dir ]]; then
        echo "$dir is not a directory"
        return 1
    fi
    
    # (N) protects against empty directories
    for item in "$dir"/*(N); do
        if [[ -d $item ]]; then
            process_directory "$item" 
        elif [[ -f $item ]]; then
            process_file "$item"
        else
            echo "unknown directory content"
            exit 1
        fi
    done
}

# process_directory $1


