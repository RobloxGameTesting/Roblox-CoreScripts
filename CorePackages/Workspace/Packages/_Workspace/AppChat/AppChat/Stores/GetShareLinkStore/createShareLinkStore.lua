local HttpService = game:GetService("HttpService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local NetworkingShareLinks = require(AppChat.Http.NetworkingShareLinks)
local result = require(AppChat.Logger):new(script.Name)

local function createShareLinkStore()
	local signal, fn = Signals.createSignal({})

	local function getShareLinkMetadataTable(p)
		return signal(p)
	end

	local dict = {}
	local function getShareLinkMetadataComputed(key: string)
		if not dict[key] then
			dict[key] = Signals.createComputed(function(p)
				return signal(p)[key]
			end)
		end
		return dict[key]
	end

	local function fetchShareLinkMetadata(callback, linkId: string, linkType: string)
		callback(NetworkingShareLinks.GetMetadata.API({ linkId = linkId, linkType = linkType }))
			:andThen(function(p)
				local responseBody = p.responseBody
				if responseBody.data then
					local decoded = HttpService:JSONDecode(responseBody.data)
					if not decoded.universeId then
						result:warning("Invalid share link metadata: ", decoded)
					end
					fn(function(p)
						local clone = table.clone(p)
						clone[linkId] = decoded
						return clone
					end)
				end
			end)
			:catch(function(err)
				result:warning("Error fetching share link metadata: ", err)
			end)
	end

	return {
		getShareLinkMetadataTable = getShareLinkMetadataTable,
		getShareLinkMetadataComputed = getShareLinkMetadataComputed,
		fetchShareLinkMetadata = fetchShareLinkMetadata,
	}
end

return createShareLinkStore