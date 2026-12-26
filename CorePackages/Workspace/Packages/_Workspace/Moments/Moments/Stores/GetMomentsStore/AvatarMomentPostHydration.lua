local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local deriveMomentFromPost = require(Moments.Utils.deriveMomentFromPost)

local function getAvatarPostPayload(p)
	local found_rbxm_data
	local found_outfit_id
	local tracks = p.tracks
	if tracks == nil then
		return nil, nil
	end

	for _, track in tracks do
		local slots = track.slots
		if slots == nil then
			continue
		end
		for _, slot in slots do
			local content = slot.content
			if content == nil then
				continue
			end

			if content.type == "avatar_annotation" then
				local outfit_id = content.value.outfit_id
				if typeof(outfit_id) == "number" and outfit_id > 0 then
					found_outfit_id = outfit_id
				end
			elseif content.type == "visual" then
				local content2 = content.value.content
				if content2 ~= nil and content2.type == "scene" then
					local rbxm_data = content2.value.rbxm_data
					if typeof(rbxm_data) == "buffer" and buffer.len(rbxm_data) > 0 then
						found_rbxm_data = rbxm_data
					end
				end
			end
		end
	end

	return found_rbxm_data, found_outfit_id
end

local function classifyPost(p, p2, rbxmData: buffer, id: number)
	local moment = deriveMomentFromPost(p.moment, p2) or p.moment
	if moment == p.moment then
		local metadata = p2.metadata
		if metadata ~= nil and typeof(metadata.caption) == "string" and metadata.caption ~= "" then
			moment = table.clone(moment)
			moment.metadata = table.clone(p.moment.metadata)
			moment.metadata.description = metadata.caption
		end
	end

	return {
		kind = "avatarMoment",
		moment = moment,
		outfit = {
			source = {
				type = "outfit",
				id = id,
			},
		},
		rbxmData = rbxmData,
	}
end

return {
	getAvatarPostPayload = getAvatarPostPayload,
	classifyPost = classifyPost,
}