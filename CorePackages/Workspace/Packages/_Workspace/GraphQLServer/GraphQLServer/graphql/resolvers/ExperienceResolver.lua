local parent = script:FindFirstAncestor("GraphQLServer").Parent
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array
local generatedTypes = require(script.Parent.Parent.generatedTypes)

return {
	Experience = {
		thumbnails = function(p, _, p2)
			local thumbnails = p2.dataLoaders.thumbnails
			if not thumbnails then
				return Promise.resolve({})
			end

			local result = thumbnails:load(p.universeId)
				:andThen(function(p)
					if not p then
						return {}
					end
					return { { url = p.imageUrl } }
				end)
				:catch(function()
					return {}
				end)
			return result
		end,
	},
	Query = {
		experienceThumbnails = function(_, p)
			return Array.map(p.universeIds, function(universeId)
				return { universeId = universeId }
			end)
		end,
	},
}