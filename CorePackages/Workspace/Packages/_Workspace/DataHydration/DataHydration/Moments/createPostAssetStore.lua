local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)
local MomentsStoreTypes = require(script.Parent.MomentsStoreTypes)

local function createPostAssetStore(options)
	local options2 = options or {}

	local momentsService = options2.momentsService or game:GetService("MomentsService")
	local v = options2.postDecoder
	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return Promise.new(function(resolve, reject)
			task.spawn(function()
				local results = table.pack(pcall(function()
					if v == nil then
						local ServiceContractsProto = require(parent.ServiceContractsProto)
						v = ServiceContractsProto.posts.postasset.post.Post
					end
					local postAsync = momentsService:FetchPostAsync(p)
					if FFlagMomentsRenderAvatarPostsInFeed then
						if typeof(postAsync) ~= "buffer" then
							error(
								`FetchPostAsync returned {typeof(postAsync)} instead of a buffer for Post {p}`
							)
						end
						local decoded = v.decode(postAsync)
						if decoded == nil then
							error(`Post decoder returned nil for Post {p} ({buffer.len(postAsync)} bytes)`)
						end
						return decoded
					end
					return v.decode(postAsync)
				end))
				if results[1] then
					resolve(results[2])
				else
					reject(results[2])
				end
			end)
		end)
	end, {
		resolver = { replaceItems = true },
	})

	return {
		getCachedPostAsset = singleEntityResolver.get,
		getAndFetchPostAsset = singleEntityResolver.getAndFetch,
		clear = singleEntityResolver.clear,
		dispose = singleEntityResolver.dispose,
	}
end

return createPostAssetStore