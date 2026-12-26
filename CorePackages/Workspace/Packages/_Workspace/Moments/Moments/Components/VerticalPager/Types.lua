local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local createPagerStore = require(script.Parent.createPagerStore)

return {}