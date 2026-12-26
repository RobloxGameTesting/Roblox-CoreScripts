local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local Dash = require(parent.Dash)

local BuildTree = require(script.BuildTree)
local PostProcessTree = require(script.PostProcessTree)
local Tokenize = require(script.Tokenize)
local Types = require(Markdown.Types)
local UnindentTags = require(script.Parent.UnindentTags)
local IndexTree = require(script.Parent.IndexTree)
local DefaultParserOptions = require(script.Parent.DefaultParserOptions)

local CommonMarkComplianceParser = {}

function CommonMarkComplianceParser.safeParse(p: string, options)
	local success, result = xpcall(function()
		return CommonMarkComplianceParser.parse(p, options)
	end, function(err)
		return `{err}\n{debug.traceback()}`
	end)
	return success, result
end

function CommonMarkComplianceParser.parse(p: string, options)
	local joined = Dash.joinDeep(DefaultParserOptions, options or {})
	local unindentTags = UnindentTags(p)
	local result = Tokenize(unindentTags, joined)
	local tree = BuildTree(result, joined)
	tree.children = PostProcessTree(tree, joined)
	return IndexTree(tree)
end

return CommonMarkComplianceParser