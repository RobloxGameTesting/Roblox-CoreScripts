local Flags = require(script.Flags)
local MarkdownViewer = require(script.Components.MarkdownViewer)
local NodeType = require(script.Enums.NodeType)
local Types = require(script.Types)
local lazyMembers = require(script.lazyMembers)

local function profile() -- 4 equivalent calls inferred from this helper
	return require(script.Parsers.RobloxMarkdown)
end

local function toRendererAst(p)
	local rendererAst = profile().toRendererAst(p) -- inferred equivalent call
	return rendererAst
end

local functions = {
	parse = function()
		return profile().parse -- inferred equivalent call
	end,
	safeParse = function()
		return profile().safeParse -- inferred equivalent call
	end,
	parseOptions = function()
		return profile().parseOptions -- inferred equivalent call
	end,
	createParser = function()
		return require(script.Adapter.createParser)
	end,
	Adapter = function()
		return table.freeze({ Rules = require(script.Adapter).Rules })
	end,
}

local Markdown = {
	Components = require(script.Components),
	Enums = require(script.Enums),
	Parsers = require(script.Parsers),
	Utils = require(script.Utils),
	parse = nil,
	safeParse = nil,

	toRendererAst = toRendererAst,
	parseOptions = nil,
	createParser = nil,
	Adapter = nil,

	Flags = Flags,
}
lazyMembers(Markdown, functions)

return Markdown