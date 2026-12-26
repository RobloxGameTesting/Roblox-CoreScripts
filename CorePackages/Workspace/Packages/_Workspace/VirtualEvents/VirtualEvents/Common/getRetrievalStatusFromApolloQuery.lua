local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local ApolloClient = require(VirtualEvents.Parent.ApolloClient)
local Http = require(VirtualEvents.Parent.Http)

local RetrievalStatus = Http.Enum.RetrievalStatus

local function getRetrievalStatusFromApolloQuery(object)
	if object.loading then
		return RetrievalStatus.Fetching
	end
	if object.data then
		return RetrievalStatus.Done
	elseif object.error then
		return RetrievalStatus.Failed
	end
	return RetrievalStatus.NotStarted
end

return getRetrievalStatusFromApolloQuery