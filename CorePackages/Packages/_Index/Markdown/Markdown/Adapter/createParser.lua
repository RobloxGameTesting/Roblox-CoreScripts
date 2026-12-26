local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local parentModule = require(script.Parent)
local CommonMark = require(parent.CommonMark)
local Types = require(Markdown.Types)

local function createParser(p)
	local extensions = if p ~= nil and p.extensions ~= nil then p.extensions else {}
	local clone = if p ~= nil and p.parserOptions ~= nil then table.clone(p.parserOptions) else {}
	local extensions2 = extensions
	if clone.extensions ~= nil then
		extensions2 = table.clone(clone.extensions)
		table.move(extensions, 1, #extensions, #extensions2 + 1, extensions2)
		table.freeze(extensions2)
	end
	clone.extensions = extensions2

	table.freeze(clone)
	local result = parentModule.build(extensions2)

	local prepareSources = table.create(#extensions2)

	for _, extension in extensions2 do
		local prepareSource = extension.prepareSource
		if prepareSource ~= nil then
			table.insert(prepareSources, prepareSource)
		end
	end

	local parser = ({})
	parser.parseOptions = clone

	function parser.parseDocument(p: string, options)
		local options2 = options or {}
		for _, prepareSource in prepareSources do
			p = prepareSource(p, options2, clone)
		end
		return CommonMark.parse(p, clone)
	end

	function parser.toRendererAst(document, options)
		return result.toRendererAst(document, options)
	end

	function parser.parse(p: string, options)
		local rendererAst = parser.toRendererAst(parser.parseDocument(p, options), options)
		return rendererAst
	end

	function parser.safeParse(p: string, p2)
		if p2 == nil then
			return pcall(parser.parse, p)
		end
		return pcall(parser.parse, p, p2)
	end

	return parser
end

return createParser