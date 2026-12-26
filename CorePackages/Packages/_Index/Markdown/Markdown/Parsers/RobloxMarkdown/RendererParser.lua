local Markdown = script:FindFirstAncestor("Markdown")
local Adapter = require(Markdown.Adapter)
local parentModule = require(script.Parent)
local Types = require(Markdown.Types)

local RendererParser = {}

function RendererParser.parse(p: string, p2)
	local rendererAst = parentModule.toRendererAst(parentModule.parse(p, p2), p2)
	return rendererAst
end

function RendererParser.safeParse(p: string, p2)
	if p2 == nil then
		return pcall(RendererParser.parse, p)
	end
	return pcall(RendererParser.parse, p, p2)
end

return RendererParser