local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local Logger = require(parent.Loggers).Logger

local result = Logger:new("InlineRichText")

return result