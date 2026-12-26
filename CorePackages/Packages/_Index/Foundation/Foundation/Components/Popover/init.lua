local Popover = require(script.Popover)
local Anchor = require(script.Anchor)
local Content = require(script.Content)

return {
	Root = Popover,
	Anchor = Anchor,
	Content = require(script.PopoverContentProxy),
}