case $- in *i*) ;; *) return;; esac
export PS1='\[\e[1;36m\]\u@\h\[\e[0m\]:\[\e[0m\]\w\[\e[0m\]\$ '
alias ll='ls -lah --color=auto'
