local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)

local factory = CommonMark.Internal.BlockQuoteParser.Factory.new()

local function isInsideBlockQuote(block): boolean -- 1 equivalent call inferred from this helper
	while block ~= nil do
		if block.kind == "BlockQuote" then
			return true
		end
		block = block:getParent()
	end
	return false
end

local NoNestedQuote = {}

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(p, object)
	local result = factory:tryStart(p, object)
	if result == nil or isInsideBlockQuote(object:getMatchedBlockParser():getBlock()) then -- inferred equivalent call
		return nil
	end
	return result
end

NoNestedQuote.Factory = Factory

function NoNestedQuote.extension()
	return {
		extendParser = function(object)
			object:customBlockParserFactory(Factory.new())
		end,
	}
end

return NoNestedQuote