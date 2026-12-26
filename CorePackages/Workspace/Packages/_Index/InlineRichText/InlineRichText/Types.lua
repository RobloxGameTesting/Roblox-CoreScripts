local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local Foundation = require(parent.Foundation)
local InlineLayout = require(parent.InlineLayout)
local TokenName = require(script.Parent.Enums.TokenName)
local NodeType = require(script.Parent.Enums.NodeType)
local LinkType = require(script.Parent.Enums.LinkType)
local LinkBehavior = require(script.Parent.Enums.LinkBehavior)

return {}