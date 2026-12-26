local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

local custom_options = require(script.Parent.custom_options)

local UniverseData = {}
UniverseData.__index = UniverseData

function UniverseData.new(data)
	return setmetatable({
		id = if data == nil or data.id == nil then nil else data.id,
		name = if data == nil or data.name == nil then nil else data.name,
		description = if data == nil or data.description == nil then nil else data.description,
		root_place_id = if data == nil or data.root_place_id == nil then nil else data.root_place_id,
		creator_type = if data == nil or data.creator_type == nil then nil else data.creator_type,
		creator_id = if data == nil or data.creator_id == nil then nil else data.creator_id,
		player_count = if data == nil or data.player_count == nil then nil else data.player_count,
		total_up_votes = if data == nil or data.total_up_votes == nil then nil else data.total_up_votes,
		total_down_votes = if data == nil or data.total_down_votes == nil then nil else data.total_down_votes,
		is_voice_supported = if data == nil or data.is_voice_supported == nil then nil else data.is_voice_supported,
		is_camera_supported = if data == nil or data.is_camera_supported == nil then nil else data.is_camera_supported,
		localized_fiat_price =
			if data == nil or data.localized_fiat_price == nil then nil else data.localized_fiat_price,
		genre_l1 = if data == nil or data.genre_l1 == nil then nil else data.genre_l1,
		genre_l2 = if data == nil or data.genre_l2 == nil then nil else data.genre_l2,
		maximum_server_size = if data == nil or data.maximum_server_size == nil then nil else data.maximum_server_size,
		created_date = if data == nil or data.created_date == nil then nil else data.created_date,
		updated_date = if data == nil or data.updated_date == nil then nil else data.updated_date,
		favorite_count = if data == nil or data.favorite_count == nil then nil else data.favorite_count,
		total_visits = if data == nil or data.total_visits == nil then nil else data.total_visits,
		canonical_url_path = if data == nil or data.canonical_url_path == nil then nil else data.canonical_url_path,
		game_minimum_age = if data == nil or data.game_minimum_age == nil then nil else data.game_minimum_age,
		game_age_display_name =
			if data == nil or data.game_age_display_name == nil then nil else data.game_age_display_name,
		content_maturity = if data == nil or data.content_maturity == nil then nil else data.content_maturity,
		is_officially_licensed =
			if data == nil or data.is_officially_licensed == nil then nil else data.is_officially_licensed,
		refund_policy_text = if data == nil or data.refund_policy_text == nil then nil else data.refund_policy_text,
		refund_article_id = if data == nil or data.refund_article_id == nil then nil else data.refund_article_id,
		preview_video_id = if data == nil or data.preview_video_id == nil then nil else data.preview_video_id,
		creation_source = if data == nil or data.creation_source == nil then nil else data.creation_source,
		promotional_text = if data == nil or data.promotional_text == nil then nil else data.promotional_text,
		moment_video_asset_id =
			if data == nil or data.moment_video_asset_id == nil then nil else data.moment_video_asset_id,
		is_community_licensed =
			if data == nil or data.is_community_licensed == nil then nil else data.is_community_licensed,
		summary = if data == nil or data.summary == nil then nil else data.summary,
		tags = if data == nil or data.tags == nil then {} else data.tags,
		rating_authority = if data == nil or data.rating_authority == nil then nil else data.rating_authority,
		age_rating_display_text =
			if data == nil or data.age_rating_display_text == nil then nil else data.age_rating_display_text,
		rating_minimized_icon_content_id = if data == nil or data.rating_minimized_icon_content_id == nil
			then nil
			else data.rating_minimized_icon_content_id,
		rating_descriptors = if data == nil or data.rating_descriptors == nil then {} else data.rating_descriptors,
		interactive_elements = if data == nil or data.interactive_elements == nil then {} else data.interactive_elements,
		rating_full_icon_content_id =
			if data == nil or data.rating_full_icon_content_id == nil then nil else data.rating_full_icon_content_id,
		rating_minimized_icon_aspect_ratio = if data == nil or data.rating_minimized_icon_aspect_ratio == nil
			then nil
			else data.rating_minimized_icon_aspect_ratio,
		rating_full_icon_aspect_ratio =
			if data == nil or data.rating_full_icon_aspect_ratio == nil then nil else data.rating_full_icon_aspect_ratio,
	}, UniverseData)
end

function UniverseData:encode(): buffer
	local source = buffer.create(0)
	local v = 0

	if self.id ~= nil then
		source, v = proto.writeTag(source, v, 1, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.id)
	end

	if self.name ~= nil then
		source, v = proto.writeTag(source, v, 2, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.name)
	end

	if self.description ~= nil then
		source, v = proto.writeTag(source, v, 3, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.description)
	end

	if self.root_place_id ~= nil then
		source, v = proto.writeTag(source, v, 4, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.root_place_id)
	end

	if self.creator_type ~= nil then
		source, v = proto.writeTag(source, v, 5, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creator_type)
	end

	if self.creator_id ~= nil then
		source, v = proto.writeTag(source, v, 6, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.creator_id)
	end

	if self.player_count ~= nil then
		source, v = proto.writeTag(source, v, 7, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.player_count)
	end

	if self.total_up_votes ~= nil then
		source, v = proto.writeTag(source, v, 8, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_up_votes)
	end

	if self.total_down_votes ~= nil then
		source, v = proto.writeTag(source, v, 9, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_down_votes)
	end

	if self.is_voice_supported ~= nil then
		source, v = proto.writeTag(source, v, 10, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_voice_supported then 1 else 0)
	end

	if self.is_camera_supported ~= nil then
		source, v = proto.writeTag(source, v, 11, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_camera_supported then 1 else 0)
	end

	if self.localized_fiat_price ~= nil then
		source, v = proto.writeTag(source, v, 12, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.localized_fiat_price)
	end

	if self.genre_l1 ~= nil then
		source, v = proto.writeTag(source, v, 13, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.genre_l1)
	end

	if self.genre_l2 ~= nil then
		source, v = proto.writeTag(source, v, 14, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.genre_l2)
	end

	if self.maximum_server_size ~= nil then
		source, v = proto.writeTag(source, v, 15, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.maximum_server_size)
	end

	if self.created_date ~= nil then
		source, v = proto.writeTag(source, v, 16, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.created_date)
	end

	if self.updated_date ~= nil then
		source, v = proto.writeTag(source, v, 17, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.updated_date)
	end

	if self.favorite_count ~= nil then
		source, v = proto.writeTag(source, v, 18, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.favorite_count)
	end

	if self.total_visits ~= nil then
		source, v = proto.writeTag(source, v, 19, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.total_visits)
	end

	if self.canonical_url_path ~= nil then
		source, v = proto.writeTag(source, v, 20, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.canonical_url_path)
	end

	if self.game_minimum_age ~= nil then
		source, v = proto.writeTag(source, v, 21, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.game_minimum_age)
	end

	if self.game_age_display_name ~= nil then
		source, v = proto.writeTag(source, v, 22, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.game_age_display_name)
	end

	if self.content_maturity ~= nil then
		source, v = proto.writeTag(source, v, 23, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.content_maturity)
	end

	if self.is_officially_licensed ~= nil then
		source, v = proto.writeTag(source, v, 24, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_officially_licensed then 1 else 0)
	end

	if self.refund_policy_text ~= nil then
		source, v = proto.writeTag(source, v, 25, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.refund_policy_text)
	end

	if self.refund_article_id ~= nil then
		source, v = proto.writeTag(source, v, 26, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.refund_article_id)
	end

	if self.preview_video_id ~= nil then
		source, v = proto.writeTag(source, v, 27, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.preview_video_id)
	end

	if self.creation_source ~= nil then
		source, v = proto.writeTag(source, v, 28, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.creation_source)
	end

	if self.promotional_text ~= nil then
		source, v = proto.writeTag(source, v, 29, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.promotional_text)
	end

	if self.moment_video_asset_id ~= nil then
		source, v = proto.writeTag(source, v, 30, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, self.moment_video_asset_id)
	end

	if self.is_community_licensed ~= nil then
		source, v = proto.writeTag(source, v, 31, proto.wireTypes.varint)
		source, v = proto.writeVarInt(source, v, if self.is_community_licensed then 1 else 0)
	end

	if self.summary ~= nil then
		source, v = proto.writeTag(source, v, 32, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.summary)
	end

	if self.tags ~= nil and #self.tags > 0 then
		for _, tag in self.tags do
			source, v = proto.writeTag(source, v, 33, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, tag)
		end
	end

	if self.rating_authority ~= nil then
		source, v = proto.writeTag(source, v, 34, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.rating_authority)
	end

	if self.age_rating_display_text ~= nil then
		source, v = proto.writeTag(source, v, 35, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.age_rating_display_text)
	end

	if self.rating_minimized_icon_content_id ~= nil then
		source, v = proto.writeTag(source, v, 36, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.rating_minimized_icon_content_id)
	end

	if self.rating_descriptors ~= nil and #self.rating_descriptors > 0 then
		for _, rating_descriptor in self.rating_descriptors do
			source, v = proto.writeTag(source, v, 37, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, rating_descriptor)
		end
	end

	if self.interactive_elements ~= nil and #self.interactive_elements > 0 then
		for _, interactive_element in self.interactive_elements do
			source, v = proto.writeTag(source, v, 38, proto.wireTypes.lengthDelimited)
			source, v = proto.writeString(source, v, interactive_element)
		end
	end

	if self.rating_full_icon_content_id ~= nil then
		source, v = proto.writeTag(source, v, 39, proto.wireTypes.lengthDelimited)
		source, v = proto.writeString(source, v, self.rating_full_icon_content_id)
	end

	if self.rating_minimized_icon_aspect_ratio ~= nil then
		source, v = proto.writeTag(source, v, 40, proto.wireTypes.i32)
		source, v = proto.writeFloat(source, v, self.rating_minimized_icon_aspect_ratio)
	end

	if self.rating_full_icon_aspect_ratio ~= nil then
		source, v = proto.writeTag(source, v, 41, proto.wireTypes.i32)
		source, v = proto.writeFloat(source, v, self.rating_full_icon_aspect_ratio)
	end

	local buf = buffer.create(v)
	buffer.copy(buf, 0, source, 0, v)
	return buf
end

function UniverseData.decode(buf: buffer)
	local universeData = UniverseData.new()
	local v = 0

	while v < buffer.len(buf) do
		local tag, v2
		tag, v2, v = proto.readTag(buf, v)

		if v2 == proto.wireTypes.varint then
			if tag == 1 then
				local id
				id, v = proto.readVarIntI64(buf, v)
				universeData.id = id
			elseif tag == 4 then
				local root_place_id
				root_place_id, v = proto.readVarIntI64(buf, v)
				universeData.root_place_id = root_place_id
			elseif tag == 6 then
				local creator_id
				creator_id, v = proto.readVarIntI64(buf, v)
				universeData.creator_id = creator_id
			elseif tag == 7 then
				local player_count
				player_count, v = proto.readVarIntI64(buf, v)
				universeData.player_count = player_count
			elseif tag == 8 then
				local total_up_votes
				total_up_votes, v = proto.readVarIntI64(buf, v)
				universeData.total_up_votes = total_up_votes
			elseif tag == 9 then
				local total_down_votes
				total_down_votes, v = proto.readVarIntI64(buf, v)
				universeData.total_down_votes = total_down_votes
			elseif tag == 10 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeData.is_voice_supported = varInt ~= 0
			elseif tag == 11 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeData.is_camera_supported = varInt ~= 0
			elseif tag == 15 then
				local maximum_server_size
				maximum_server_size, v = proto.readVarIntI64(buf, v)
				universeData.maximum_server_size = maximum_server_size
			elseif tag == 18 then
				local favorite_count
				favorite_count, v = proto.readVarIntI64(buf, v)
				universeData.favorite_count = favorite_count
			elseif tag == 19 then
				local total_visits
				total_visits, v = proto.readVarIntI64(buf, v)
				universeData.total_visits = total_visits
			elseif tag == 21 then
				local game_minimum_age
				game_minimum_age, v = proto.readVarIntI32(buf, v)
				universeData.game_minimum_age = game_minimum_age
			elseif tag == 24 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeData.is_officially_licensed = varInt ~= 0
			elseif tag == 27 then
				local preview_video_id
				preview_video_id, v = proto.readVarIntI64(buf, v)
				universeData.preview_video_id = preview_video_id
			elseif tag == 30 then
				local moment_video_asset_id
				moment_video_asset_id, v = proto.readVarIntI64(buf, v)
				universeData.moment_video_asset_id = moment_video_asset_id
			elseif tag == 31 then
				local varInt
				varInt, v = proto.readVarInt(buf, v)
				universeData.is_community_licensed = varInt ~= 0
			else
				local _, v3 = proto.readVarInt(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.lengthDelimited then
			if tag == 2 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.name = buffer.tostring(buf2)
			elseif tag == 3 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.description = buffer.tostring(buf2)
			elseif tag == 5 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.creator_type = buffer.tostring(buf2)
			elseif tag == 12 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.localized_fiat_price = buffer.tostring(buf2)
			elseif tag == 13 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.genre_l1 = buffer.tostring(buf2)
			elseif tag == 14 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.genre_l2 = buffer.tostring(buf2)
			elseif tag == 16 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.created_date = buffer.tostring(buf2)
			elseif tag == 17 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.updated_date = buffer.tostring(buf2)
			elseif tag == 20 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.canonical_url_path = buffer.tostring(buf2)
			elseif tag == 22 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.game_age_display_name = buffer.tostring(buf2)
			elseif tag == 23 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.content_maturity = buffer.tostring(buf2)
			elseif tag == 25 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.refund_policy_text = buffer.tostring(buf2)
			elseif tag == 26 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.refund_article_id = buffer.tostring(buf2)
			elseif tag == 28 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.creation_source = buffer.tostring(buf2)
			elseif tag == 29 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.promotional_text = buffer.tostring(buf2)
			elseif tag == 32 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.summary = buffer.tostring(buf2)
			elseif tag == 33 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(universeData.tags, buffer.tostring(buf2))
			elseif tag == 34 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.rating_authority = buffer.tostring(buf2)
			elseif tag == 35 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.age_rating_display_text = buffer.tostring(buf2)
			elseif tag == 36 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.rating_minimized_icon_content_id = buffer.tostring(buf2)
			elseif tag == 37 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(universeData.rating_descriptors, buffer.tostring(buf2))
			elseif tag == 38 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				table.insert(universeData.interactive_elements, buffer.tostring(buf2))
			elseif tag == 39 then
				local buf2
				buf2, v = proto.readBuffer(buf, v)
				universeData.rating_full_icon_content_id = buffer.tostring(buf2)
			else
				local varInt
				varInt, v = proto.readVarInt(buf, v)

				v += varInt
			end
		elseif v2 == proto.wireTypes.i32 then
			if tag == 40 then
				local rating_minimized_icon_aspect_ratio
				rating_minimized_icon_aspect_ratio, v = proto.readFloat(buf, v)
				universeData.rating_minimized_icon_aspect_ratio = rating_minimized_icon_aspect_ratio
			elseif tag == 41 then
				local rating_full_icon_aspect_ratio
				rating_full_icon_aspect_ratio, v = proto.readFloat(buf, v)
				universeData.rating_full_icon_aspect_ratio = rating_full_icon_aspect_ratio
			else
				local _, v3 = proto.readFixed32(buf, v)
				v = v3
			end
		elseif v2 == proto.wireTypes.i64 then
			local _, v3 = proto.readFixed64(buf, v)
			v = v3
		else
			error("Unsupported wire type: " .. v2)
		end
	end

	return universeData
end

function UniverseData:jsonEncode()
	local v = {}

	if self.id ~= nil then
		v.id = self.id
	end

	if self.name ~= nil then
		v.name = self.name
	end

	if self.description ~= nil then
		v.description = self.description
	end

	if self.root_place_id ~= nil then
		v.rootPlaceId = self.root_place_id
	end

	if self.creator_type ~= nil then
		v.creatorType = self.creator_type
	end

	if self.creator_id ~= nil then
		v.creatorId = self.creator_id
	end

	if self.player_count ~= nil then
		v.playerCount = self.player_count
	end

	if self.total_up_votes ~= nil then
		v.totalUpVotes = self.total_up_votes
	end

	if self.total_down_votes ~= nil then
		v.totalDownVotes = self.total_down_votes
	end

	if self.is_voice_supported ~= nil then
		v.isVoiceSupported = self.is_voice_supported
	end

	if self.is_camera_supported ~= nil then
		v.isCameraSupported = self.is_camera_supported
	end

	if self.localized_fiat_price ~= nil then
		v.localizedFiatPrice = self.localized_fiat_price
	end

	if self.genre_l1 ~= nil then
		v.genreL1 = self.genre_l1
	end

	if self.genre_l2 ~= nil then
		v.genreL2 = self.genre_l2
	end

	if self.maximum_server_size ~= nil then
		v.maximumServerSize = self.maximum_server_size
	end

	if self.created_date ~= nil then
		v.createdDate = self.created_date
	end

	if self.updated_date ~= nil then
		v.updatedDate = self.updated_date
	end

	if self.favorite_count ~= nil then
		v.favoriteCount = self.favorite_count
	end

	if self.total_visits ~= nil then
		v.totalVisits = self.total_visits
	end

	if self.canonical_url_path ~= nil then
		v.canonicalUrlPath = self.canonical_url_path
	end

	if self.game_minimum_age ~= nil then
		v.gameMinimumAge = self.game_minimum_age
	end

	if self.game_age_display_name ~= nil then
		v.gameAgeDisplayName = self.game_age_display_name
	end

	if self.content_maturity ~= nil then
		v.contentMaturity = self.content_maturity
	end

	if self.is_officially_licensed ~= nil then
		v.isOfficiallyLicensed = self.is_officially_licensed
	end

	if self.refund_policy_text ~= nil then
		v.refundPolicyText = self.refund_policy_text
	end

	if self.refund_article_id ~= nil then
		v.refundArticleId = self.refund_article_id
	end

	if self.preview_video_id ~= nil then
		v.previewVideoId = self.preview_video_id
	end

	if self.creation_source ~= nil then
		v.creationSource = self.creation_source
	end

	if self.promotional_text ~= nil then
		v.promotionalText = self.promotional_text
	end

	if self.moment_video_asset_id ~= nil then
		v.momentVideoAssetId = self.moment_video_asset_id
	end

	if self.is_community_licensed ~= nil then
		v.isCommunityLicensed = self.is_community_licensed
	end

	if self.summary ~= nil then
		v.summary = self.summary
	end

	if self.tags ~= nil and #self.tags > 0 then
		local tags = {}
		for _, tag in self.tags do
			table.insert(tags, tag)
		end
		v.tags = tags
	end

	if self.rating_authority ~= nil then
		v.ratingAuthority = self.rating_authority
	end

	if self.age_rating_display_text ~= nil then
		v.ageRatingDisplayText = self.age_rating_display_text
	end

	if self.rating_minimized_icon_content_id ~= nil then
		v.ratingMinimizedIconContentId = self.rating_minimized_icon_content_id
	end

	if self.rating_descriptors ~= nil and #self.rating_descriptors > 0 then
		local ratingDescriptors = {}
		for _, rating_descriptor in self.rating_descriptors do
			table.insert(ratingDescriptors, rating_descriptor)
		end
		v.ratingDescriptors = ratingDescriptors
	end

	if self.interactive_elements ~= nil and #self.interactive_elements > 0 then
		local interactiveElements = {}
		for _, interactive_element in self.interactive_elements do
			table.insert(interactiveElements, interactive_element)
		end
		v.interactiveElements = interactiveElements
	end

	if self.rating_full_icon_content_id ~= nil then
		v.ratingFullIconContentId = self.rating_full_icon_content_id
	end

	if self.rating_minimized_icon_aspect_ratio ~= nil then
		v.ratingMinimizedIconAspectRatio = proto.json.serializeNumber(self.rating_minimized_icon_aspect_ratio)
	end

	if self.rating_full_icon_aspect_ratio ~= nil then
		v.ratingFullIconAspectRatio = proto.json.serializeNumber(self.rating_full_icon_aspect_ratio)
	end

	return v
end

function UniverseData:jsonDecode()
	local universeData = UniverseData.new()

	if self.id ~= nil then
		universeData.id = self.id
	end

	if self.name ~= nil then
		universeData.name = self.name
	end

	if self.description ~= nil then
		universeData.description = self.description
	end

	if self.root_place_id ~= nil then
		universeData.root_place_id = self.root_place_id
	end

	if self.rootPlaceId ~= nil then
		universeData.root_place_id = self.rootPlaceId
	end

	if self.creator_type ~= nil then
		universeData.creator_type = self.creator_type
	end

	if self.creatorType ~= nil then
		universeData.creator_type = self.creatorType
	end

	if self.creator_id ~= nil then
		universeData.creator_id = self.creator_id
	end

	if self.creatorId ~= nil then
		universeData.creator_id = self.creatorId
	end

	if self.player_count ~= nil then
		universeData.player_count = self.player_count
	end

	if self.playerCount ~= nil then
		universeData.player_count = self.playerCount
	end

	if self.total_up_votes ~= nil then
		universeData.total_up_votes = self.total_up_votes
	end

	if self.totalUpVotes ~= nil then
		universeData.total_up_votes = self.totalUpVotes
	end

	if self.total_down_votes ~= nil then
		universeData.total_down_votes = self.total_down_votes
	end

	if self.totalDownVotes ~= nil then
		universeData.total_down_votes = self.totalDownVotes
	end

	if self.is_voice_supported ~= nil then
		universeData.is_voice_supported = self.is_voice_supported
	end

	if self.isVoiceSupported ~= nil then
		universeData.is_voice_supported = self.isVoiceSupported
	end

	if self.is_camera_supported ~= nil then
		universeData.is_camera_supported = self.is_camera_supported
	end

	if self.isCameraSupported ~= nil then
		universeData.is_camera_supported = self.isCameraSupported
	end

	if self.localized_fiat_price ~= nil then
		universeData.localized_fiat_price = self.localized_fiat_price
	end

	if self.localizedFiatPrice ~= nil then
		universeData.localized_fiat_price = self.localizedFiatPrice
	end

	if self.genre_l1 ~= nil then
		universeData.genre_l1 = self.genre_l1
	end

	if self.genreL1 ~= nil then
		universeData.genre_l1 = self.genreL1
	end

	if self.genre_l2 ~= nil then
		universeData.genre_l2 = self.genre_l2
	end

	if self.genreL2 ~= nil then
		universeData.genre_l2 = self.genreL2
	end

	if self.maximum_server_size ~= nil then
		universeData.maximum_server_size = self.maximum_server_size
	end

	if self.maximumServerSize ~= nil then
		universeData.maximum_server_size = self.maximumServerSize
	end

	if self.created_date ~= nil then
		universeData.created_date = self.created_date
	end

	if self.createdDate ~= nil then
		universeData.created_date = self.createdDate
	end

	if self.updated_date ~= nil then
		universeData.updated_date = self.updated_date
	end

	if self.updatedDate ~= nil then
		universeData.updated_date = self.updatedDate
	end

	if self.favorite_count ~= nil then
		universeData.favorite_count = self.favorite_count
	end

	if self.favoriteCount ~= nil then
		universeData.favorite_count = self.favoriteCount
	end

	if self.total_visits ~= nil then
		universeData.total_visits = self.total_visits
	end

	if self.totalVisits ~= nil then
		universeData.total_visits = self.totalVisits
	end

	if self.canonical_url_path ~= nil then
		universeData.canonical_url_path = self.canonical_url_path
	end

	if self.canonicalUrlPath ~= nil then
		universeData.canonical_url_path = self.canonicalUrlPath
	end

	if self.game_minimum_age ~= nil then
		universeData.game_minimum_age = self.game_minimum_age
	end

	if self.gameMinimumAge ~= nil then
		universeData.game_minimum_age = self.gameMinimumAge
	end

	if self.game_age_display_name ~= nil then
		universeData.game_age_display_name = self.game_age_display_name
	end

	if self.gameAgeDisplayName ~= nil then
		universeData.game_age_display_name = self.gameAgeDisplayName
	end

	if self.content_maturity ~= nil then
		universeData.content_maturity = self.content_maturity
	end

	if self.contentMaturity ~= nil then
		universeData.content_maturity = self.contentMaturity
	end

	if self.is_officially_licensed ~= nil then
		universeData.is_officially_licensed = self.is_officially_licensed
	end

	if self.isOfficiallyLicensed ~= nil then
		universeData.is_officially_licensed = self.isOfficiallyLicensed
	end

	if self.refund_policy_text ~= nil then
		universeData.refund_policy_text = self.refund_policy_text
	end

	if self.refundPolicyText ~= nil then
		universeData.refund_policy_text = self.refundPolicyText
	end

	if self.refund_article_id ~= nil then
		universeData.refund_article_id = self.refund_article_id
	end

	if self.refundArticleId ~= nil then
		universeData.refund_article_id = self.refundArticleId
	end

	if self.preview_video_id ~= nil then
		universeData.preview_video_id = self.preview_video_id
	end

	if self.previewVideoId ~= nil then
		universeData.preview_video_id = self.previewVideoId
	end

	if self.creation_source ~= nil then
		universeData.creation_source = self.creation_source
	end

	if self.creationSource ~= nil then
		universeData.creation_source = self.creationSource
	end

	if self.promotional_text ~= nil then
		universeData.promotional_text = self.promotional_text
	end

	if self.promotionalText ~= nil then
		universeData.promotional_text = self.promotionalText
	end

	if self.moment_video_asset_id ~= nil then
		universeData.moment_video_asset_id = self.moment_video_asset_id
	end

	if self.momentVideoAssetId ~= nil then
		universeData.moment_video_asset_id = self.momentVideoAssetId
	end

	if self.is_community_licensed ~= nil then
		universeData.is_community_licensed = self.is_community_licensed
	end

	if self.isCommunityLicensed ~= nil then
		universeData.is_community_licensed = self.isCommunityLicensed
	end

	if self.summary ~= nil then
		universeData.summary = self.summary
	end

	if self.tags ~= nil then
		local tags = {}
		for _, tag in self.tags do
			table.insert(tags, tag)
		end

		universeData.tags = tags
	end

	if self.rating_authority ~= nil then
		universeData.rating_authority = self.rating_authority
	end

	if self.ratingAuthority ~= nil then
		universeData.rating_authority = self.ratingAuthority
	end

	if self.age_rating_display_text ~= nil then
		universeData.age_rating_display_text = self.age_rating_display_text
	end

	if self.ageRatingDisplayText ~= nil then
		universeData.age_rating_display_text = self.ageRatingDisplayText
	end

	if self.rating_minimized_icon_content_id ~= nil then
		universeData.rating_minimized_icon_content_id = self.rating_minimized_icon_content_id
	end

	if self.ratingMinimizedIconContentId ~= nil then
		universeData.rating_minimized_icon_content_id = self.ratingMinimizedIconContentId
	end

	if self.rating_descriptors ~= nil then
		local rating_descriptors = {}
		for _, rating_descriptor in self.rating_descriptors do
			table.insert(rating_descriptors, rating_descriptor)
		end

		universeData.rating_descriptors = rating_descriptors
	end

	if self.ratingDescriptors ~= nil then
		local rating_descriptors = {}
		for _, ratingDescriptor in self.ratingDescriptors do
			table.insert(rating_descriptors, ratingDescriptor)
		end

		universeData.rating_descriptors = rating_descriptors
	end

	if self.interactive_elements ~= nil then
		local interactive_elements = {}
		for _, interactive_element in self.interactive_elements do
			table.insert(interactive_elements, interactive_element)
		end

		universeData.interactive_elements = interactive_elements
	end

	if self.interactiveElements ~= nil then
		local interactive_elements = {}
		for _, interactiveElement in self.interactiveElements do
			table.insert(interactive_elements, interactiveElement)
		end

		universeData.interactive_elements = interactive_elements
	end

	if self.rating_full_icon_content_id ~= nil then
		universeData.rating_full_icon_content_id = self.rating_full_icon_content_id
	end

	if self.ratingFullIconContentId ~= nil then
		universeData.rating_full_icon_content_id = self.ratingFullIconContentId
	end

	if self.rating_minimized_icon_aspect_ratio ~= nil then
		universeData.rating_minimized_icon_aspect_ratio = proto.json.deserializeNumber(self.rating_minimized_icon_aspect_ratio)
	end

	if self.ratingMinimizedIconAspectRatio ~= nil then
		universeData.rating_minimized_icon_aspect_ratio = proto.json.deserializeNumber(self.ratingMinimizedIconAspectRatio)
	end

	if self.rating_full_icon_aspect_ratio ~= nil then
		universeData.rating_full_icon_aspect_ratio = proto.json.deserializeNumber(self.rating_full_icon_aspect_ratio)
	end

	if self.ratingFullIconAspectRatio ~= nil then
		universeData.rating_full_icon_aspect_ratio = proto.json.deserializeNumber(self.ratingFullIconAspectRatio)
	end

	return universeData
end

UniverseData.descriptor = {
	name = "UniverseData",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseData",
}

v.UniverseData = UniverseData

typeRegistry.default:register(v.UniverseData)

return { UniverseData = v.UniverseData }