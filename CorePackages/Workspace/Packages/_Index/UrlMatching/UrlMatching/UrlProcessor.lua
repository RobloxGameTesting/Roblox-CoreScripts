local parent = script.Parent
local parent2 = parent.Parent

local UrlMatcher = require(script.Parent.UrlMatcher)
local UrlValidation = require(script.Parent.UrlValidation)
local Types = require(script.Parent.Types)
local Cryo = require(parent2.Cryo)

local UrlProcessor = {}
UrlProcessor.__index = UrlProcessor

function UrlProcessor.new(options, urlMap)
	local union = Cryo.Dictionary.union(options or {}, { pathPatterns = Cryo.Dictionary.keys(urlMap) })
	local self = {
		_urlMatcher = UrlMatcher.new(union),
		_urlMap = urlMap,
	}
	setmetatable(self, UrlProcessor)
	return self
end

function UrlProcessor:process(p: string)
	local match = self._urlMatcher:match(p)
	return Cryo.List.filterMap(match, function(p)
		local success, result = UrlValidation.validateUrlMatch(p, self._urlMap)
		if success then
			return {
				startIndex = p.startIndex,
				endIndex = p.endIndex,
				result = result,
			}
		end
		return nil
	end)
end

return UrlProcessor