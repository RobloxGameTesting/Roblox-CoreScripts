local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local AppComposition = require(parent.AppComposition)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Layout = AppComposition.CompositionTags.Layout

return {}