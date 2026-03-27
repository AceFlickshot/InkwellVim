" lightline: inkwell — minimal futurism
" Near-invisible bar. One accent. Mode color only.

let s:bg    = [ '#121212', '233' ]
let s:bg1   = [ '#1c1c1c', '234' ]
let s:fg    = [ '#a8a8a8', '248' ]
let s:dim   = [ '#6c6c6c', '242' ]
let s:ghost = [ '#444444', '238' ]
let s:dark  = [ '#303030', '236' ]
let s:ice   = [ '#87d7ff', '117' ]
let s:red   = [ '#d75f5f', '167' ]
let s:green = [ '#87af87', '108' ]

let s:p = {'normal': {}, 'inactive': {}, 'insert': {}, 'replace': {}, 'visual': {}, 'tabline': {}}

let s:p.normal.left    = [ [ s:bg, s:ice ], [ s:dim, s:bg1 ] ]
let s:p.normal.middle  = [ [ s:ghost, s:bg ] ]
let s:p.normal.right   = [ [ s:dim, s:bg1 ], [ s:ghost, s:bg ] ]

let s:p.insert.left    = [ [ s:bg, s:green ], [ s:dim, s:bg1 ] ]
let s:p.replace.left   = [ [ s:bg, s:red ], [ s:dim, s:bg1 ] ]
let s:p.visual.left    = [ [ s:bg, s:dim ], [ s:dim, s:bg1 ] ]

let s:p.inactive.left   = [ [ s:ghost, s:bg ], [ s:ghost, s:bg ] ]
let s:p.inactive.middle = [ [ s:ghost, s:bg ] ]
let s:p.inactive.right  = [ [ s:ghost, s:bg ] ]

let s:p.tabline.left   = [ [ s:ghost, s:bg ] ]
let s:p.tabline.tabsel = [ [ s:fg, s:bg1 ] ]
let s:p.tabline.middle = [ [ s:ghost, s:bg ] ]
let s:p.tabline.right  = [ [ s:ghost, s:bg ] ]

let s:p.normal.error   = [ [ s:red, s:bg ] ]
let s:p.normal.warning = [ [ s:ice, s:bg ] ]

let g:lightline#colorscheme#inkwell#palette = lightline#colorscheme#flatten(s:p)
