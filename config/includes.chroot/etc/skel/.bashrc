case $- in *i*) ;; *) return;; esac
export PS1='\[\e[1;31m\]\u@\h\[\e[0m\]:\[\e[1;37m\]\w\[\e[0m\]\$ '
alias ll='ls -lah --color=auto'
