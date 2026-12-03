# Desktop-only zsh config (Fedora laptop). Sourced by ~/.zshrc.

alias o='xdg-open'
alias open='xdg-open'

alias zen='flatpak run app.zen_browser.zen'
alias paraview='flatpak run org.paraview.ParaView'
compdef _files paraview

# Updates: light skips slow local builds; update_all runs everything
alias update='print -P "%F{yellow}skipping cargo, guix, julia pkgs (slow builds), use update_all for those%f" && topgrade --disable cargo guix julia'
alias update_all='topgrade'

# Remind me to use topgrade instead of a plain `dnf upgrade/update`
autoload -Uz add-zsh-hook
_topgrade_reminder() {
    [[ $1 =~ '(^|[[:space:]])dnf[[:space:]]+(upgrade|update)' ]] &&
        print -P '%F{yellow}💡 tip: `update` (light) or `update_all` (incl. cargo/guix/julia builds)%f'
}
add-zsh-hook preexec _topgrade_reminder
