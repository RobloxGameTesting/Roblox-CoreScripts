local CommonMark = script:FindFirstAncestor("CommonMark")
local InlineParserContext = require(CommonMark.parser.InlineParserContext)
local LinkInfo = require(CommonMark.parser.beta.LinkInfo)
local LinkProcessor = require(CommonMark.parser.beta.LinkProcessor)
local LinkResult = require(CommonMark.parser.beta.LinkResult)
local Nodes = require(CommonMark.node.Nodes)
local Scanner = require(CommonMark.parser.beta.Scanner)

local CoreLinkProcessor = {}
CoreLinkProcessor.__index = CoreLinkProcessor

function CoreLinkProcessor.new(a: boolean?, b: boolean?)
	return setmetatable({
		_linkEnabled = a ~= false,
		_imageEnabled = b ~= false,
	}, CoreLinkProcessor)
end

local function process(p, object, object2, destination: string?, title: string?)
	local marker = object:marker()
	if marker ~= nil and marker.literal == "!" and p._imageEnabled then
		return LinkResult.wrapTextIn(Nodes.Image(destination, title), object2:position()):includeMarker()
	end
	if not p._linkEnabled then
		return LinkResult.none()
	end
	return LinkResult.wrapTextIn(Nodes.Link(destination, title), object2:position())
end

function CoreLinkProcessor.process(p, object, object2, object3)
	if object:destination() ~= nil then
		return process(p, object, object2, object:destination(), object:title())
	end

	local label = object:label()
	local v = if label ~= nil and label ~= "" then label else object:text()
	local definition = object3:getDefinition("LinkReferenceDefinition", v)
	if definition ~= nil then
		return process(p, object, object2, definition.destination, definition.title)
	end
	return LinkResult.none()
end

return CoreLinkProcessor