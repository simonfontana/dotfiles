-- Set the leader before anything maps keys with it
vim.g.mapleader = ' '

require('simonfontana')             -- options and autocommands
require('plugins')                  -- installs and sets up the plugins
require('lsp')                      -- language servers, installed by Mason
require('simonfontana.keybindings') -- needs which-key, so after the plugins
