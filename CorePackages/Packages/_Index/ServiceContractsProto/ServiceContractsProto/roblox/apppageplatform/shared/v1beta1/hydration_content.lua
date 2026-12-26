local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = ({})

local badge_data = require(script.Parent.badge_data)

local buy_robux_bonus_item_data = require(script.Parent.buy_robux_bonus_item_data)

local buy_robux_pending_transfer_data = require(script.Parent.buy_robux_pending_transfer_data)
local buy_robux_product_data = require(script.Parent.buy_robux_product_data)
local universe_data = require(script.Parent.universe_data)

local universe_user_favorite_data = require(script.Parent.universe_user_favorite_data)

local universe_user_follow_data = require(script.Parent.universe_user_follow_data)

local universe_user_follow_limit_data = require(script.Parent.universe_user_follow_limit_data)
local universe_user_vote_data = require(script.Parent.universe_user_vote_data)

local universe_user_vote_feedback_metadata_data = require(script.Parent.universe_user_vote_feedback_metadata_data)
local creator_data = require(script.Parent.creator_data)
local event_data = require(script.Parent.event_data)
local song_data = require(script.Parent.song_data)
local game_pass_data = require(script.Parent.game_pass_data)
local playability_data = require(script.Parent.playability_data)
local media_asset_data = require(script.Parent.media_asset_data)
local social_link_data = require(script.Parent.social_link_data)

local marketplace_catalog_category_data = require(script.Parent.marketplace_catalog_category_data)
local marketplace_asset_data = require(script.Parent.marketplace_asset_data)
local marketplace_bundle_data = require(script.Parent.marketplace_bundle_data)
local marketplace_look_data = require(script.Parent.marketplace_look_data)

local marketplace_item_user_favorite_data = require(script.Parent.marketplace_item_user_favorite_data)
local catalog_sort_data = require(script.Parent.catalog_sort_data)

local game_developer_product_data = require(script.Parent.game_developer_product_data)
local game_subscription_data = require(script.Parent.game_subscription_data)
local age_recommendation_data = require(script.Parent.age_recommendation_data)
local user_profile_data = require(script.Parent.user_profile_data)
local moment_data = require(script.Parent.moment_data)
local community_data = require(script.Parent.community_data)

local community_user_membership_data = require(script.Parent.community_user_membership_data)

local friend_recommendation_data = require(script.Parent.friend_recommendation_data)
local notification_badge_data = require(script.Parent.notification_badge_data)

local universe_private_server_data = require(script.Parent.universe_private_server_data)
local collectible_item_data = require(script.Parent.collectible_item_data)
local leaderboard_stats_data = require(script.Parent.leaderboard_stats_data)

local user_library_saved_state_data = require(script.Parent.user_library_saved_state_data)
local vote_data = require(script.Parent.vote_data)

local HydrationContent = {}
HydrationContent.__index = HydrationContent

function HydrationContent.new(data)
	return setmetatable({
		badge = if data == nil or data.badge == nil then {} else data.badge,
		universe = if data == nil or data.universe == nil then {} else data.universe,
		creator = if data == nil or data.creator == nil then {} else data.creator,
		event = if data == nil or data.event == nil then {} else data.event,
		song = if data == nil or data.song == nil then {} else data.song,
		game_pass = if data == nil or data.game_pass == nil then {} else data.game_pass,
		media_asset = if data == nil or data.media_asset == nil then {} else data.media_asset,
		social_link = if data == nil or data.social_link == nil then {} else data.social_link,
		game_developer_product =
			if data == nil or data.game_developer_product == nil then {} else data.game_developer_product,
		game_subscription = if data == nil or data.game_subscription == nil then {} else data.game_subscription,
		marketplace_catalog_category =
			if data == nil or data.marketplace_catalog_category == nil then {} else data.marketplace_catalog_category,
		marketplace_asset = if data == nil or data.marketplace_asset == nil then {} else data.marketplace_asset,
		marketplace_bundle = if data == nil or data.marketplace_bundle == nil then {} else data.marketplace_bundle,
		marketplace_look = if data == nil or data.marketplace_look == nil then {} else data.marketplace_look,
		catalog_sort = if data == nil or data.catalog_sort == nil then {} else data.catalog_sort,
		age_recommendation = if data == nil or data.age_recommendation == nil then {} else data.age_recommendation,
		universe_user_follow = if data == nil or data.universe_user_follow == nil then {} else data.universe_user_follow,
		universe_user_vote = if data == nil or data.universe_user_vote == nil then {} else data.universe_user_vote,
		user_profile = if data == nil or data.user_profile == nil then {} else data.user_profile,
		universe_user_favorite =
			if data == nil or data.universe_user_favorite == nil then {} else data.universe_user_favorite,
		playability = if data == nil or data.playability == nil then {} else data.playability,
		universe_user_follow_limit =
			if data == nil or data.universe_user_follow_limit == nil then {} else data.universe_user_follow_limit,
		universe_user_vote_feedback_metadata = if data == nil or data.universe_user_vote_feedback_metadata == nil
			then {}
			else data.universe_user_vote_feedback_metadata,
		moment = if data == nil or data.moment == nil then {} else data.moment,
		community = if data == nil or data.community == nil then {} else data.community,
		community_user_membership =
			if data == nil or data.community_user_membership == nil then {} else data.community_user_membership,
		friend_recommendation =
			if data == nil or data.friend_recommendation == nil then {} else data.friend_recommendation,
		universe_private_server =
			if data == nil or data.universe_private_server == nil then {} else data.universe_private_server,
		notification_badge = if data == nil or data.notification_badge == nil then {} else data.notification_badge,
		collectible_item = if data == nil or data.collectible_item == nil then {} else data.collectible_item,
		leaderboard_stats = if data == nil or data.leaderboard_stats == nil then {} else data.leaderboard_stats,
		marketplace_asset_user_favorite = if data == nil or data.marketplace_asset_user_favorite == nil
			then {}
			else data.marketplace_asset_user_favorite,
		marketplace_bundle_user_favorite = if data == nil or data.marketplace_bundle_user_favorite == nil
			then {}
			else data.marketplace_bundle_user_favorite,
		buy_robux_one_time_product =
			if data == nil or data.buy_robux_one_time_product == nil then {} else data.buy_robux_one_time_product,
		buy_robux_subscription_product = if data == nil or data.buy_robux_subscription_product == nil
			then {}
			else data.buy_robux_subscription_product,
		buy_robux_pending_transfer =
			if data == nil or data.buy_robux_pending_transfer == nil then {} else data.buy_robux_pending_transfer,
		buy_robux_bonus_item = if data == nil or data.buy_robux_bonus_item == nil then {} else data.buy_robux_bonus_item,
		user_library_saved_state =
			if data == nil or data.user_library_saved_state == nil then {} else data.user_library_saved_state,
		game_pass_vote = if data == nil or data.game_pass_vote == nil then {} else data.game_pass_vote,
	}, HydrationContent)
end

function HydrationContent:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.badge ~= nil and next(self.badge) ~= nil then
		for k, v3 in self.badge do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe ~= nil and next(self.universe) ~= nil then
		for k, v3 in self.universe do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.creator ~= nil and next(self.creator) ~= nil then
		for k, v3 in self.creator do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 3, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.event ~= nil and next(self.event) ~= nil then
		for k, v3 in self.event do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 4, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.song ~= nil and next(self.song) ~= nil then
		for k, v3 in self.song do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 5, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.game_pass ~= nil and next(self.game_pass) ~= nil then
		for k, v3 in self.game_pass do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 6, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.media_asset ~= nil and next(self.media_asset) ~= nil then
		for k, v3 in self.media_asset do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 7, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.social_link ~= nil and next(self.social_link) ~= nil then
		for k, v3 in self.social_link do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 8, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.game_developer_product ~= nil and next(self.game_developer_product) ~= nil then
		for k, v3 in self.game_developer_product do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 9, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.game_subscription ~= nil and next(self.game_subscription) ~= nil then
		for k, v3 in self.game_subscription do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 10, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.marketplace_catalog_category ~= nil and next(self.marketplace_catalog_category) ~= nil then
		for k, v3 in self.marketplace_catalog_category do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 11, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.marketplace_asset ~= nil and next(self.marketplace_asset) ~= nil then
		for k, v3 in self.marketplace_asset do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 12, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.marketplace_bundle ~= nil and next(self.marketplace_bundle) ~= nil then
		for k, v3 in self.marketplace_bundle do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 13, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.marketplace_look ~= nil and next(self.marketplace_look) ~= nil then
		for k, v3 in self.marketplace_look do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 14, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.catalog_sort ~= nil and next(self.catalog_sort) ~= nil then
		for k, v3 in self.catalog_sort do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 15, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.age_recommendation ~= nil and next(self.age_recommendation) ~= nil then
		for k, v3 in self.age_recommendation do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 16, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe_user_follow ~= nil and next(self.universe_user_follow) ~= nil then
		for k, v3 in self.universe_user_follow do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 17, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe_user_vote ~= nil and next(self.universe_user_vote) ~= nil then
		for k, v3 in self.universe_user_vote do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 18, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.user_profile ~= nil and next(self.user_profile) ~= nil then
		for k, v3 in self.user_profile do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 19, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe_user_favorite ~= nil and next(self.universe_user_favorite) ~= nil then
		for k, v3 in self.universe_user_favorite do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 20, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.playability ~= nil and next(self.playability) ~= nil then
		for k, v3 in self.playability do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 21, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe_user_follow_limit ~= nil and next(self.universe_user_follow_limit) ~= nil then
		for k, v3 in self.universe_user_follow_limit do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 22, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe_user_vote_feedback_metadata ~= nil and next(self.universe_user_vote_feedback_metadata) ~= nil then
		for k, value in self.universe_user_vote_feedback_metadata do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local buf2 = value:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 23, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.moment ~= nil and next(self.moment) ~= nil then
		for k, v3 in self.moment do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 24, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.community ~= nil and next(self.community) ~= nil then
		for k, v3 in self.community do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 25, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.community_user_membership ~= nil and next(self.community_user_membership) ~= nil then
		for k, v3 in self.community_user_membership do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 26, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.friend_recommendation ~= nil and next(self.friend_recommendation) ~= nil then
		for k, v3 in self.friend_recommendation do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 27, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.universe_private_server ~= nil and next(self.universe_private_server) ~= nil then
		for k, v3 in self.universe_private_server do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 28, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.notification_badge ~= nil and next(self.notification_badge) ~= nil then
		for k, v3 in self.notification_badge do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 29, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.collectible_item ~= nil and next(self.collectible_item) ~= nil then
		for k, v3 in self.collectible_item do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 30, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.leaderboard_stats ~= nil and next(self.leaderboard_stats) ~= nil then
		for k, leaderboard_stat in self.leaderboard_stats do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local leaderboardStatBuf = leaderboard_stat:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, leaderboardStatBuf, buffer.len(leaderboardStatBuf))
			source, v2 = proto.writeTag(source, v2, 31, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.marketplace_asset_user_favorite ~= nil and next(self.marketplace_asset_user_favorite) ~= nil then
		for k, v3 in self.marketplace_asset_user_favorite do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 32, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.marketplace_bundle_user_favorite ~= nil and next(self.marketplace_bundle_user_favorite) ~= nil then
		for k, v3 in self.marketplace_bundle_user_favorite do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 33, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.buy_robux_one_time_product ~= nil and next(self.buy_robux_one_time_product) ~= nil then
		for k, v3 in self.buy_robux_one_time_product do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 34, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.buy_robux_subscription_product ~= nil and next(self.buy_robux_subscription_product) ~= nil then
		for k, v3 in self.buy_robux_subscription_product do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 35, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.buy_robux_pending_transfer ~= nil and next(self.buy_robux_pending_transfer) ~= nil then
		for k, v3 in self.buy_robux_pending_transfer do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 36, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.buy_robux_bonus_item ~= nil and next(self.buy_robux_bonus_item) ~= nil then
		for k, v3 in self.buy_robux_bonus_item do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 37, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	if self.user_library_saved_state ~= nil and next(self.user_library_saved_state) ~= nil then
		for k, state in self.user_library_saved_state do
			local buf = buffer.create(0)

			local v3, v4 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeString(v3, v4, k)
			local buf2 = state:encode()
			v3, v4 = proto.writeTag(v3, v4, 2, proto.wireTypes.lengthDelimited)
			v3, v4 = proto.writeBuffer(v3, v4, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 38, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v3, v4)
		end
	end

	if self.game_pass_vote ~= nil and next(self.game_pass_vote) ~= nil then
		for k, v3 in self.game_pass_vote do
			local buf = buffer.create(0)

			local v4, v5 = proto.writeTag(buf, 0, 1, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeString(v4, v5, k)
			local buf2 = v3:encode()
			v4, v5 = proto.writeTag(v4, v5, 2, proto.wireTypes.lengthDelimited)
			v4, v5 = proto.writeBuffer(v4, v5, buf2, buffer.len(buf2))
			source, v2 = proto.writeTag(source, v2, 39, proto.wireTypes.lengthDelimited)
			source, v2 = proto.writeBuffer(source, v2, v4, v5)
		end
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent.decode(buf: buffer)
	local hydrationContent = HydrationContent.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_BadgeEntry.decode(buf2)

				local badgeData = badge_data.BadgeData.new()

				hydrationContent.badge[decoded.key or ""] = decoded.value or badgeData
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniverseEntry.decode(buf2)

				local universeData = universe_data.UniverseData.new()

				hydrationContent.universe[decoded.key or ""] = decoded.value or universeData
			elseif tag == 3 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_CreatorEntry.decode(buf2)

				local creatorData = creator_data.CreatorData.new()

				hydrationContent.creator[decoded.key or ""] = decoded.value or creatorData
			elseif tag == 4 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_EventEntry.decode(buf2)

				local eventData = event_data.EventData.new()

				hydrationContent.event[decoded.key or ""] = decoded.value or eventData
			elseif tag == 5 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_SongEntry.decode(buf2)

				local songData = song_data.SongData.new()

				hydrationContent.song[decoded.key or ""] = decoded.value or songData
			elseif tag == 6 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_GamePassEntry.decode(buf2)

				local gamePassData = game_pass_data.GamePassData.new()

				hydrationContent.game_pass[decoded.key or ""] = decoded.value or gamePassData
			elseif tag == 7 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MediaAssetEntry.decode(buf2)

				local mediaAssetData = media_asset_data.MediaAssetData.new()

				hydrationContent.media_asset[decoded.key or ""] = decoded.value or mediaAssetData
			elseif tag == 8 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_SocialLinkEntry.decode(buf2)

				local socialLinkData = social_link_data.SocialLinkData.new()

				hydrationContent.social_link[decoded.key or ""] = decoded.value or socialLinkData
			elseif tag == 9 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_GameDeveloperProductEntry.decode(buf2)

				local gameDeveloperProductData = game_developer_product_data.GameDeveloperProductData.new()

				hydrationContent.game_developer_product[decoded.key or ""] = decoded.value or gameDeveloperProductData
			elseif tag == 10 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_GameSubscriptionEntry.decode(buf2)

				local gameSubscriptionData = game_subscription_data.GameSubscriptionData.new()

				hydrationContent.game_subscription[decoded.key or ""] = decoded.value or gameSubscriptionData
			elseif tag == 11 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MarketplaceCatalogCategoryEntry.decode(buf2)

				local marketplaceCatalogCategoryData = marketplace_catalog_category_data.MarketplaceCatalogCategoryData.new()

				hydrationContent.marketplace_catalog_category[decoded.key or ""] = decoded.value
					or marketplaceCatalogCategoryData
			elseif tag == 12 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MarketplaceAssetEntry.decode(buf2)

				local marketplaceAssetData = marketplace_asset_data.MarketplaceAssetData.new()

				hydrationContent.marketplace_asset[decoded.key or ""] = decoded.value or marketplaceAssetData
			elseif tag == 13 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MarketplaceBundleEntry.decode(buf2)

				local marketplaceBundleData = marketplace_bundle_data.MarketplaceBundleData.new()

				hydrationContent.marketplace_bundle[decoded.key or ""] = decoded.value or marketplaceBundleData
			elseif tag == 14 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MarketplaceLookEntry.decode(buf2)

				local marketplaceLookData = marketplace_look_data.MarketplaceLookData.new()

				hydrationContent.marketplace_look[decoded.key or ""] = decoded.value or marketplaceLookData
			elseif tag == 15 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_CatalogSortEntry.decode(buf2)

				local catalogSortData = catalog_sort_data.CatalogSortData.new()

				hydrationContent.catalog_sort[decoded.key or ""] = decoded.value or catalogSortData
			elseif tag == 16 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_AgeRecommendationEntry.decode(buf2)

				local ageRecommendationData = age_recommendation_data.AgeRecommendationData.new()

				hydrationContent.age_recommendation[decoded.key or ""] = decoded.value or ageRecommendationData
			elseif tag == 17 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniverseUserFollowEntry.decode(buf2)

				local universeUserFollowData = universe_user_follow_data.UniverseUserFollowData.new()

				hydrationContent.universe_user_follow[decoded.key or ""] = decoded.value or universeUserFollowData
			elseif tag == 18 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniverseUserVoteEntry.decode(buf2)

				local universeUserVoteData = universe_user_vote_data.UniverseUserVoteData.new()

				hydrationContent.universe_user_vote[decoded.key or ""] = decoded.value or universeUserVoteData
			elseif tag == 19 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UserProfileEntry.decode(buf2)

				local userProfileData = user_profile_data.UserProfileData.new()

				hydrationContent.user_profile[decoded.key or ""] = decoded.value or userProfileData
			elseif tag == 20 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniverseUserFavoriteEntry.decode(buf2)

				local universeUserFavoriteData = universe_user_favorite_data.UniverseUserFavoriteData.new()

				hydrationContent.universe_user_favorite[decoded.key or ""] = decoded.value or universeUserFavoriteData
			elseif tag == 21 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_PlayabilityEntry.decode(buf2)

				local playabilityData = playability_data.PlayabilityData.new()

				hydrationContent.playability[decoded.key or ""] = decoded.value or playabilityData
			elseif tag == 22 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniverseUserFollowLimitEntry.decode(buf2)

				local universeUserFollowLimitData = universe_user_follow_limit_data.UniverseUserFollowLimitData.new()

				hydrationContent.universe_user_follow_limit[decoded.key or ""] = decoded.value
					or universeUserFollowLimitData
			elseif tag == 23 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniverseUserVoteFeedbackMetadataEntry.decode(buf2)

				local universeUserVoteFeedbackMetadataData = universe_user_vote_feedback_metadata_data.UniverseUserVoteFeedbackMetadataData.new()

				hydrationContent.universe_user_vote_feedback_metadata[decoded.key or ""] = decoded.value
					or universeUserVoteFeedbackMetadataData
			elseif tag == 24 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MomentEntry.decode(buf2)

				local momentData = moment_data.MomentData.new()

				hydrationContent.moment[decoded.key or ""] = decoded.value or momentData
			elseif tag == 25 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_CommunityEntry.decode(buf2)

				local communityData = community_data.CommunityData.new()

				hydrationContent.community[decoded.key or ""] = decoded.value or communityData
			elseif tag == 26 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_CommunityUserMembershipEntry.decode(buf2)

				local communityUserMembershipData = community_user_membership_data.CommunityUserMembershipData.new()

				hydrationContent.community_user_membership[decoded.key or ""] = decoded.value
					or communityUserMembershipData
			elseif tag == 27 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_FriendRecommendationEntry.decode(buf2)

				local friendRecommendationData = friend_recommendation_data.FriendRecommendationData.new()

				hydrationContent.friend_recommendation[decoded.key or ""] = decoded.value or friendRecommendationData
			elseif tag == 28 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UniversePrivateServerEntry.decode(buf2)

				local universePrivateServerData = universe_private_server_data.UniversePrivateServerData.new()

				hydrationContent.universe_private_server[decoded.key or ""] = decoded.value or universePrivateServerData
			elseif tag == 29 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_NotificationBadgeEntry.decode(buf2)

				local notificationBadgeData = notification_badge_data.NotificationBadgeData.new()

				hydrationContent.notification_badge[decoded.key or ""] = decoded.value or notificationBadgeData
			elseif tag == 30 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_CollectibleItemEntry.decode(buf2)

				local collectibleItemData = collectible_item_data.CollectibleItemData.new()

				hydrationContent.collectible_item[decoded.key or ""] = decoded.value or collectibleItemData
			elseif tag == 31 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_LeaderboardStatsEntry.decode(buf2)

				local leaderboardStatsData = leaderboard_stats_data.LeaderboardStatsData.new()

				hydrationContent.leaderboard_stats[decoded.key or ""] = decoded.value or leaderboardStatsData
			elseif tag == 32 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MarketplaceAssetUserFavoriteEntry.decode(buf2)

				local marketplaceItemUserFavoriteData = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.new()

				hydrationContent.marketplace_asset_user_favorite[decoded.key or ""] = decoded.value
					or marketplaceItemUserFavoriteData
			elseif tag == 33 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_MarketplaceBundleUserFavoriteEntry.decode(buf2)

				local marketplaceItemUserFavoriteData = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.new()

				hydrationContent.marketplace_bundle_user_favorite[decoded.key or ""] = decoded.value
					or marketplaceItemUserFavoriteData
			elseif tag == 34 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_BuyRobuxOneTimeProductEntry.decode(buf2)

				local buyRobuxOneTimeProductData = buy_robux_product_data.BuyRobuxOneTimeProductData.new()

				hydrationContent.buy_robux_one_time_product[decoded.key or ""] = decoded.value
					or buyRobuxOneTimeProductData
			elseif tag == 35 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_BuyRobuxSubscriptionProductEntry.decode(buf2)

				local buyRobuxSubscriptionProductData = buy_robux_product_data.BuyRobuxSubscriptionProductData.new()

				hydrationContent.buy_robux_subscription_product[decoded.key or ""] = decoded.value
					or buyRobuxSubscriptionProductData
			elseif tag == 36 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_BuyRobuxPendingTransferEntry.decode(buf2)

				local buyRobuxPendingTransferData = buy_robux_pending_transfer_data.BuyRobuxPendingTransferData.new()

				hydrationContent.buy_robux_pending_transfer[decoded.key or ""] = decoded.value
					or buyRobuxPendingTransferData
			elseif tag == 37 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_BuyRobuxBonusItemEntry.decode(buf2)

				local buyRobuxBonusItemData = buy_robux_bonus_item_data.BuyRobuxBonusItemData.new()

				hydrationContent.buy_robux_bonus_item[decoded.key or ""] = decoded.value or buyRobuxBonusItemData
			elseif tag == 38 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_UserLibrarySavedStateEntry.decode(buf2)

				local userLibrarySavedStateData = user_library_saved_state_data.UserLibrarySavedStateData.new()

				hydrationContent.user_library_saved_state[decoded.key or ""] = decoded.value
					or userLibrarySavedStateData
			elseif tag == 39 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)

				local decoded = v.HydrationContent_GamePassVoteEntry.decode(buf2)

				local voteData = vote_data.VoteData.new()

				hydrationContent.game_pass_vote[decoded.key or ""] = decoded.value or voteData
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent
end

function HydrationContent:jsonEncode()
	local v2 = {}

	if self.badge ~= nil and next(self.badge) ~= nil then
		local badge = {}
		for k, v3 in self.badge do
			badge[k] = v3:jsonEncode()
		end
		v2.badge = badge
	end

	if self.universe ~= nil and next(self.universe) ~= nil then
		local universe = {}
		for k, v3 in self.universe do
			universe[k] = v3:jsonEncode()
		end
		v2.universe = universe
	end

	if self.creator ~= nil and next(self.creator) ~= nil then
		local creator = {}
		for k, v3 in self.creator do
			creator[k] = v3:jsonEncode()
		end
		v2.creator = creator
	end

	if self.event ~= nil and next(self.event) ~= nil then
		local event = {}
		for k, v3 in self.event do
			event[k] = v3:jsonEncode()
		end
		v2.event = event
	end

	if self.song ~= nil and next(self.song) ~= nil then
		local song = {}
		for k, v3 in self.song do
			song[k] = v3:jsonEncode()
		end
		v2.song = song
	end

	if self.game_pass ~= nil and next(self.game_pass) ~= nil then
		local gamePass = {}
		for k, v3 in self.game_pass do
			gamePass[k] = v3:jsonEncode()
		end
		v2.gamePass = gamePass
	end

	if self.media_asset ~= nil and next(self.media_asset) ~= nil then
		local mediaAsset = {}
		for k, v3 in self.media_asset do
			mediaAsset[k] = v3:jsonEncode()
		end
		v2.mediaAsset = mediaAsset
	end

	if self.social_link ~= nil and next(self.social_link) ~= nil then
		local socialLink = {}
		for k, v3 in self.social_link do
			socialLink[k] = v3:jsonEncode()
		end
		v2.socialLink = socialLink
	end

	if self.game_developer_product ~= nil and next(self.game_developer_product) ~= nil then
		local gameDeveloperProduct = {}
		for k, v3 in self.game_developer_product do
			gameDeveloperProduct[k] = v3:jsonEncode()
		end
		v2.gameDeveloperProduct = gameDeveloperProduct
	end

	if self.game_subscription ~= nil and next(self.game_subscription) ~= nil then
		local gameSubscription = {}
		for k, v3 in self.game_subscription do
			gameSubscription[k] = v3:jsonEncode()
		end
		v2.gameSubscription = gameSubscription
	end

	if self.marketplace_catalog_category ~= nil and next(self.marketplace_catalog_category) ~= nil then
		local marketplaceCatalogCategory = {}
		for k, v3 in self.marketplace_catalog_category do
			marketplaceCatalogCategory[k] = v3:jsonEncode()
		end
		v2.marketplaceCatalogCategory = marketplaceCatalogCategory
	end

	if self.marketplace_asset ~= nil and next(self.marketplace_asset) ~= nil then
		local marketplaceAsset = {}
		for k, v3 in self.marketplace_asset do
			marketplaceAsset[k] = v3:jsonEncode()
		end
		v2.marketplaceAsset = marketplaceAsset
	end

	if self.marketplace_bundle ~= nil and next(self.marketplace_bundle) ~= nil then
		local marketplaceBundle = {}
		for k, v3 in self.marketplace_bundle do
			marketplaceBundle[k] = v3:jsonEncode()
		end
		v2.marketplaceBundle = marketplaceBundle
	end

	if self.marketplace_look ~= nil and next(self.marketplace_look) ~= nil then
		local marketplaceLook = {}
		for k, v3 in self.marketplace_look do
			marketplaceLook[k] = v3:jsonEncode()
		end
		v2.marketplaceLook = marketplaceLook
	end

	if self.catalog_sort ~= nil and next(self.catalog_sort) ~= nil then
		local catalogSort = {}
		for k, v3 in self.catalog_sort do
			catalogSort[k] = v3:jsonEncode()
		end
		v2.catalogSort = catalogSort
	end

	if self.age_recommendation ~= nil and next(self.age_recommendation) ~= nil then
		local ageRecommendation = {}
		for k, v3 in self.age_recommendation do
			ageRecommendation[k] = v3:jsonEncode()
		end
		v2.ageRecommendation = ageRecommendation
	end

	if self.universe_user_follow ~= nil and next(self.universe_user_follow) ~= nil then
		local universeUserFollow = {}
		for k, v3 in self.universe_user_follow do
			universeUserFollow[k] = v3:jsonEncode()
		end
		v2.universeUserFollow = universeUserFollow
	end

	if self.universe_user_vote ~= nil and next(self.universe_user_vote) ~= nil then
		local universeUserVote = {}
		for k, v3 in self.universe_user_vote do
			universeUserVote[k] = v3:jsonEncode()
		end
		v2.universeUserVote = universeUserVote
	end

	if self.user_profile ~= nil and next(self.user_profile) ~= nil then
		local userProfile = {}
		for k, v3 in self.user_profile do
			userProfile[k] = v3:jsonEncode()
		end
		v2.userProfile = userProfile
	end

	if self.universe_user_favorite ~= nil and next(self.universe_user_favorite) ~= nil then
		local universeUserFavorite = {}
		for k, v3 in self.universe_user_favorite do
			universeUserFavorite[k] = v3:jsonEncode()
		end
		v2.universeUserFavorite = universeUserFavorite
	end

	if self.playability ~= nil and next(self.playability) ~= nil then
		local playability = {}
		for k, v3 in self.playability do
			playability[k] = v3:jsonEncode()
		end
		v2.playability = playability
	end

	if self.universe_user_follow_limit ~= nil and next(self.universe_user_follow_limit) ~= nil then
		local universeUserFollowLimit = {}
		for k, v3 in self.universe_user_follow_limit do
			universeUserFollowLimit[k] = v3:jsonEncode()
		end
		v2.universeUserFollowLimit = universeUserFollowLimit
	end

	if self.universe_user_vote_feedback_metadata ~= nil and next(self.universe_user_vote_feedback_metadata) ~= nil then
		local universeUserVoteFeedbackMetadata = {}
		for k, value in self.universe_user_vote_feedback_metadata do
			universeUserVoteFeedbackMetadata[k] = value:jsonEncode()
		end
		v2.universeUserVoteFeedbackMetadata = universeUserVoteFeedbackMetadata
	end

	if self.moment ~= nil and next(self.moment) ~= nil then
		local moment = {}
		for k, v3 in self.moment do
			moment[k] = v3:jsonEncode()
		end
		v2.moment = moment
	end

	if self.community ~= nil and next(self.community) ~= nil then
		local community = {}
		for k, v3 in self.community do
			community[k] = v3:jsonEncode()
		end
		v2.community = community
	end

	if self.community_user_membership ~= nil and next(self.community_user_membership) ~= nil then
		local communityUserMembership = {}
		for k, v3 in self.community_user_membership do
			communityUserMembership[k] = v3:jsonEncode()
		end
		v2.communityUserMembership = communityUserMembership
	end

	if self.friend_recommendation ~= nil and next(self.friend_recommendation) ~= nil then
		local friendRecommendation = {}
		for k, v3 in self.friend_recommendation do
			friendRecommendation[k] = v3:jsonEncode()
		end
		v2.friendRecommendation = friendRecommendation
	end

	if self.universe_private_server ~= nil and next(self.universe_private_server) ~= nil then
		local universePrivateServer = {}
		for k, v3 in self.universe_private_server do
			universePrivateServer[k] = v3:jsonEncode()
		end
		v2.universePrivateServer = universePrivateServer
	end

	if self.notification_badge ~= nil and next(self.notification_badge) ~= nil then
		local notificationBadge = {}
		for k, v3 in self.notification_badge do
			notificationBadge[k] = v3:jsonEncode()
		end
		v2.notificationBadge = notificationBadge
	end

	if self.collectible_item ~= nil and next(self.collectible_item) ~= nil then
		local collectibleItem = {}
		for k, v3 in self.collectible_item do
			collectibleItem[k] = v3:jsonEncode()
		end
		v2.collectibleItem = collectibleItem
	end

	if self.leaderboard_stats ~= nil and next(self.leaderboard_stats) ~= nil then
		local leaderboardStats = {}
		for k, leaderboard_stat in self.leaderboard_stats do
			leaderboardStats[k] = leaderboard_stat:jsonEncode()
		end
		v2.leaderboardStats = leaderboardStats
	end

	if self.marketplace_asset_user_favorite ~= nil and next(self.marketplace_asset_user_favorite) ~= nil then
		local marketplaceAssetUserFavorite = {}
		for k, v3 in self.marketplace_asset_user_favorite do
			marketplaceAssetUserFavorite[k] = v3:jsonEncode()
		end
		v2.marketplaceAssetUserFavorite = marketplaceAssetUserFavorite
	end

	if self.marketplace_bundle_user_favorite ~= nil and next(self.marketplace_bundle_user_favorite) ~= nil then
		local marketplaceBundleUserFavorite = {}
		for k, v3 in self.marketplace_bundle_user_favorite do
			marketplaceBundleUserFavorite[k] = v3:jsonEncode()
		end
		v2.marketplaceBundleUserFavorite = marketplaceBundleUserFavorite
	end

	if self.buy_robux_one_time_product ~= nil and next(self.buy_robux_one_time_product) ~= nil then
		local buyRobuxOneTimeProduct = {}
		for k, v3 in self.buy_robux_one_time_product do
			buyRobuxOneTimeProduct[k] = v3:jsonEncode()
		end
		v2.buyRobuxOneTimeProduct = buyRobuxOneTimeProduct
	end

	if self.buy_robux_subscription_product ~= nil and next(self.buy_robux_subscription_product) ~= nil then
		local buyRobuxSubscriptionProduct = {}
		for k, v3 in self.buy_robux_subscription_product do
			buyRobuxSubscriptionProduct[k] = v3:jsonEncode()
		end
		v2.buyRobuxSubscriptionProduct = buyRobuxSubscriptionProduct
	end

	if self.buy_robux_pending_transfer ~= nil and next(self.buy_robux_pending_transfer) ~= nil then
		local buyRobuxPendingTransfer = {}
		for k, v3 in self.buy_robux_pending_transfer do
			buyRobuxPendingTransfer[k] = v3:jsonEncode()
		end
		v2.buyRobuxPendingTransfer = buyRobuxPendingTransfer
	end

	if self.buy_robux_bonus_item ~= nil and next(self.buy_robux_bonus_item) ~= nil then
		local buyRobuxBonusItem = {}
		for k, v3 in self.buy_robux_bonus_item do
			buyRobuxBonusItem[k] = v3:jsonEncode()
		end
		v2.buyRobuxBonusItem = buyRobuxBonusItem
	end

	if self.user_library_saved_state ~= nil and next(self.user_library_saved_state) ~= nil then
		local userLibrarySavedState = {}
		for k, state in self.user_library_saved_state do
			userLibrarySavedState[k] = state:jsonEncode()
		end
		v2.userLibrarySavedState = userLibrarySavedState
	end

	if self.game_pass_vote ~= nil and next(self.game_pass_vote) ~= nil then
		local gamePassVote = {}
		for k, v3 in self.game_pass_vote do
			gamePassVote[k] = v3:jsonEncode()
		end
		v2.gamePassVote = gamePassVote
	end

	return v2
end

function HydrationContent:jsonDecode()
	local hydrationContent = HydrationContent.new()

	if self.badge ~= nil then
		local badge = {}
		for k, v2 in self.badge do
			badge[k] = badge_data.BadgeData.jsonDecode(v2)
		end

		hydrationContent.badge = badge
	end

	if self.universe ~= nil then
		local universe = {}
		for k, v2 in self.universe do
			universe[k] = universe_data.UniverseData.jsonDecode(v2)
		end

		hydrationContent.universe = universe
	end

	if self.creator ~= nil then
		local creator = {}
		for k, v2 in self.creator do
			creator[k] = creator_data.CreatorData.jsonDecode(v2)
		end

		hydrationContent.creator = creator
	end

	if self.event ~= nil then
		local event = {}
		for k, v2 in self.event do
			event[k] = event_data.EventData.jsonDecode(v2)
		end

		hydrationContent.event = event
	end

	if self.song ~= nil then
		local song = {}
		for k, v2 in self.song do
			song[k] = song_data.SongData.jsonDecode(v2)
		end

		hydrationContent.song = song
	end

	if self.game_pass ~= nil then
		local game_pass = {}
		for k, v2 in self.game_pass do
			game_pass[k] = game_pass_data.GamePassData.jsonDecode(v2)
		end

		hydrationContent.game_pass = game_pass
	end

	if self.gamePass ~= nil then
		local game_pass = {}
		for k, v2 in self.gamePass do
			game_pass[k] = game_pass_data.GamePassData.jsonDecode(v2)
		end

		hydrationContent.game_pass = game_pass
	end

	if self.media_asset ~= nil then
		local media_asset = {}
		for k, v2 in self.media_asset do
			media_asset[k] = media_asset_data.MediaAssetData.jsonDecode(v2)
		end

		hydrationContent.media_asset = media_asset
	end

	if self.mediaAsset ~= nil then
		local media_asset = {}
		for k, v2 in self.mediaAsset do
			media_asset[k] = media_asset_data.MediaAssetData.jsonDecode(v2)
		end

		hydrationContent.media_asset = media_asset
	end

	if self.social_link ~= nil then
		local social_link = {}
		for k, v2 in self.social_link do
			social_link[k] = social_link_data.SocialLinkData.jsonDecode(v2)
		end

		hydrationContent.social_link = social_link
	end

	if self.socialLink ~= nil then
		local social_link = {}
		for k, v2 in self.socialLink do
			social_link[k] = social_link_data.SocialLinkData.jsonDecode(v2)
		end

		hydrationContent.social_link = social_link
	end

	if self.game_developer_product ~= nil then
		local game_developer_product = {}
		for k, v2 in self.game_developer_product do
			game_developer_product[k] = game_developer_product_data.GameDeveloperProductData.jsonDecode(
				v2
			)
		end

		hydrationContent.game_developer_product = game_developer_product
	end

	if self.gameDeveloperProduct ~= nil then
		local game_developer_product = {}
		for k, v2 in self.gameDeveloperProduct do
			game_developer_product[k] = game_developer_product_data.GameDeveloperProductData.jsonDecode(
				v2
			)
		end

		hydrationContent.game_developer_product = game_developer_product
	end

	if self.game_subscription ~= nil then
		local game_subscription = {}
		for k, v2 in self.game_subscription do
			game_subscription[k] = game_subscription_data.GameSubscriptionData.jsonDecode(v2)
		end

		hydrationContent.game_subscription = game_subscription
	end

	if self.gameSubscription ~= nil then
		local game_subscription = {}
		for k, v2 in self.gameSubscription do
			game_subscription[k] = game_subscription_data.GameSubscriptionData.jsonDecode(v2)
		end

		hydrationContent.game_subscription = game_subscription
	end

	if self.marketplace_catalog_category ~= nil then
		local marketplace_catalog_category = {}
		for k, v2 in self.marketplace_catalog_category do
			marketplace_catalog_category[k] = marketplace_catalog_category_data.MarketplaceCatalogCategoryData.jsonDecode(
				v2
			)
		end

		hydrationContent.marketplace_catalog_category = marketplace_catalog_category
	end

	if self.marketplaceCatalogCategory ~= nil then
		local marketplace_catalog_category = {}
		for k, v2 in self.marketplaceCatalogCategory do
			marketplace_catalog_category[k] = marketplace_catalog_category_data.MarketplaceCatalogCategoryData.jsonDecode(
				v2
			)
		end

		hydrationContent.marketplace_catalog_category = marketplace_catalog_category
	end

	if self.marketplace_asset ~= nil then
		local marketplace_asset = {}
		for k, v2 in self.marketplace_asset do
			marketplace_asset[k] = marketplace_asset_data.MarketplaceAssetData.jsonDecode(v2)
		end

		hydrationContent.marketplace_asset = marketplace_asset
	end

	if self.marketplaceAsset ~= nil then
		local marketplace_asset = {}
		for k, v2 in self.marketplaceAsset do
			marketplace_asset[k] = marketplace_asset_data.MarketplaceAssetData.jsonDecode(v2)
		end

		hydrationContent.marketplace_asset = marketplace_asset
	end

	if self.marketplace_bundle ~= nil then
		local marketplace_bundle = {}
		for k, v2 in self.marketplace_bundle do
			marketplace_bundle[k] = marketplace_bundle_data.MarketplaceBundleData.jsonDecode(v2)
		end

		hydrationContent.marketplace_bundle = marketplace_bundle
	end

	if self.marketplaceBundle ~= nil then
		local marketplace_bundle = {}
		for k, v2 in self.marketplaceBundle do
			marketplace_bundle[k] = marketplace_bundle_data.MarketplaceBundleData.jsonDecode(v2)
		end

		hydrationContent.marketplace_bundle = marketplace_bundle
	end

	if self.marketplace_look ~= nil then
		local marketplace_look = {}
		for k, v2 in self.marketplace_look do
			marketplace_look[k] = marketplace_look_data.MarketplaceLookData.jsonDecode(v2)
		end

		hydrationContent.marketplace_look = marketplace_look
	end

	if self.marketplaceLook ~= nil then
		local marketplace_look = {}
		for k, v2 in self.marketplaceLook do
			marketplace_look[k] = marketplace_look_data.MarketplaceLookData.jsonDecode(v2)
		end

		hydrationContent.marketplace_look = marketplace_look
	end

	if self.catalog_sort ~= nil then
		local catalog_sort = {}
		for k, v2 in self.catalog_sort do
			catalog_sort[k] = catalog_sort_data.CatalogSortData.jsonDecode(v2)
		end

		hydrationContent.catalog_sort = catalog_sort
	end

	if self.catalogSort ~= nil then
		local catalog_sort = {}
		for k, v2 in self.catalogSort do
			catalog_sort[k] = catalog_sort_data.CatalogSortData.jsonDecode(v2)
		end

		hydrationContent.catalog_sort = catalog_sort
	end

	if self.age_recommendation ~= nil then
		local age_recommendation = {}
		for k, v2 in self.age_recommendation do
			age_recommendation[k] = age_recommendation_data.AgeRecommendationData.jsonDecode(v2)
		end

		hydrationContent.age_recommendation = age_recommendation
	end

	if self.ageRecommendation ~= nil then
		local age_recommendation = {}
		for k, v2 in self.ageRecommendation do
			age_recommendation[k] = age_recommendation_data.AgeRecommendationData.jsonDecode(v2)
		end

		hydrationContent.age_recommendation = age_recommendation
	end

	if self.universe_user_follow ~= nil then
		local universe_user_follow = {}
		for k, v2 in self.universe_user_follow do
			universe_user_follow[k] = universe_user_follow_data.UniverseUserFollowData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_user_follow = universe_user_follow
	end

	if self.universeUserFollow ~= nil then
		local universe_user_follow = {}
		for k, v2 in self.universeUserFollow do
			universe_user_follow[k] = universe_user_follow_data.UniverseUserFollowData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_user_follow = universe_user_follow
	end

	if self.universe_user_vote ~= nil then
		local universe_user_vote = {}
		for k, v2 in self.universe_user_vote do
			universe_user_vote[k] = universe_user_vote_data.UniverseUserVoteData.jsonDecode(v2)
		end

		hydrationContent.universe_user_vote = universe_user_vote
	end

	if self.universeUserVote ~= nil then
		local universe_user_vote = {}
		for k, v2 in self.universeUserVote do
			universe_user_vote[k] = universe_user_vote_data.UniverseUserVoteData.jsonDecode(v2)
		end

		hydrationContent.universe_user_vote = universe_user_vote
	end

	if self.user_profile ~= nil then
		local user_profile = {}
		for k, v2 in self.user_profile do
			user_profile[k] = user_profile_data.UserProfileData.jsonDecode(v2)
		end

		hydrationContent.user_profile = user_profile
	end

	if self.userProfile ~= nil then
		local user_profile = {}
		for k, v2 in self.userProfile do
			user_profile[k] = user_profile_data.UserProfileData.jsonDecode(v2)
		end

		hydrationContent.user_profile = user_profile
	end

	if self.universe_user_favorite ~= nil then
		local universe_user_favorite = {}
		for k, v2 in self.universe_user_favorite do
			universe_user_favorite[k] = universe_user_favorite_data.UniverseUserFavoriteData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_user_favorite = universe_user_favorite
	end

	if self.universeUserFavorite ~= nil then
		local universe_user_favorite = {}
		for k, v2 in self.universeUserFavorite do
			universe_user_favorite[k] = universe_user_favorite_data.UniverseUserFavoriteData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_user_favorite = universe_user_favorite
	end

	if self.playability ~= nil then
		local playability = {}
		for k, v2 in self.playability do
			playability[k] = playability_data.PlayabilityData.jsonDecode(v2)
		end

		hydrationContent.playability = playability
	end

	if self.universe_user_follow_limit ~= nil then
		local universe_user_follow_limit = {}
		for k, v2 in self.universe_user_follow_limit do
			universe_user_follow_limit[k] = universe_user_follow_limit_data.UniverseUserFollowLimitData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_user_follow_limit = universe_user_follow_limit
	end

	if self.universeUserFollowLimit ~= nil then
		local universe_user_follow_limit = {}
		for k, v2 in self.universeUserFollowLimit do
			universe_user_follow_limit[k] = universe_user_follow_limit_data.UniverseUserFollowLimitData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_user_follow_limit = universe_user_follow_limit
	end

	if self.universe_user_vote_feedback_metadata ~= nil then
		local universe_user_vote_feedback_metadata = {}
		for k, value in self.universe_user_vote_feedback_metadata do
			universe_user_vote_feedback_metadata[k] = universe_user_vote_feedback_metadata_data.UniverseUserVoteFeedbackMetadataData.jsonDecode(
				value
			)
		end

		hydrationContent.universe_user_vote_feedback_metadata = universe_user_vote_feedback_metadata
	end

	if self.universeUserVoteFeedbackMetadata ~= nil then
		local universe_user_vote_feedback_metadata = {}
		for k, value in self.universeUserVoteFeedbackMetadata do
			universe_user_vote_feedback_metadata[k] = universe_user_vote_feedback_metadata_data.UniverseUserVoteFeedbackMetadataData.jsonDecode(
				value
			)
		end

		hydrationContent.universe_user_vote_feedback_metadata = universe_user_vote_feedback_metadata
	end

	if self.moment ~= nil then
		local moment = {}
		for k, v2 in self.moment do
			moment[k] = moment_data.MomentData.jsonDecode(v2)
		end

		hydrationContent.moment = moment
	end

	if self.community ~= nil then
		local community = {}
		for k, v2 in self.community do
			community[k] = community_data.CommunityData.jsonDecode(v2)
		end

		hydrationContent.community = community
	end

	if self.community_user_membership ~= nil then
		local community_user_membership = {}
		for k, v2 in self.community_user_membership do
			community_user_membership[k] = community_user_membership_data.CommunityUserMembershipData.jsonDecode(
				v2
			)
		end

		hydrationContent.community_user_membership = community_user_membership
	end

	if self.communityUserMembership ~= nil then
		local community_user_membership = {}
		for k, v2 in self.communityUserMembership do
			community_user_membership[k] = community_user_membership_data.CommunityUserMembershipData.jsonDecode(
				v2
			)
		end

		hydrationContent.community_user_membership = community_user_membership
	end

	if self.friend_recommendation ~= nil then
		local friend_recommendation = {}
		for k, v2 in self.friend_recommendation do
			friend_recommendation[k] = friend_recommendation_data.FriendRecommendationData.jsonDecode(
				v2
			)
		end

		hydrationContent.friend_recommendation = friend_recommendation
	end

	if self.friendRecommendation ~= nil then
		local friend_recommendation = {}
		for k, v2 in self.friendRecommendation do
			friend_recommendation[k] = friend_recommendation_data.FriendRecommendationData.jsonDecode(
				v2
			)
		end

		hydrationContent.friend_recommendation = friend_recommendation
	end

	if self.universe_private_server ~= nil then
		local universe_private_server = {}
		for k, v2 in self.universe_private_server do
			universe_private_server[k] = universe_private_server_data.UniversePrivateServerData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_private_server = universe_private_server
	end

	if self.universePrivateServer ~= nil then
		local universe_private_server = {}
		for k, v2 in self.universePrivateServer do
			universe_private_server[k] = universe_private_server_data.UniversePrivateServerData.jsonDecode(
				v2
			)
		end

		hydrationContent.universe_private_server = universe_private_server
	end

	if self.notification_badge ~= nil then
		local notification_badge = {}
		for k, v2 in self.notification_badge do
			notification_badge[k] = notification_badge_data.NotificationBadgeData.jsonDecode(v2)
		end

		hydrationContent.notification_badge = notification_badge
	end

	if self.notificationBadge ~= nil then
		local notification_badge = {}
		for k, v2 in self.notificationBadge do
			notification_badge[k] = notification_badge_data.NotificationBadgeData.jsonDecode(v2)
		end

		hydrationContent.notification_badge = notification_badge
	end

	if self.collectible_item ~= nil then
		local collectible_item = {}
		for k, v2 in self.collectible_item do
			collectible_item[k] = collectible_item_data.CollectibleItemData.jsonDecode(v2)
		end

		hydrationContent.collectible_item = collectible_item
	end

	if self.collectibleItem ~= nil then
		local collectible_item = {}
		for k, v2 in self.collectibleItem do
			collectible_item[k] = collectible_item_data.CollectibleItemData.jsonDecode(v2)
		end

		hydrationContent.collectible_item = collectible_item
	end

	if self.leaderboard_stats ~= nil then
		local leaderboard_stats = {}
		for k, leaderboard_stat in self.leaderboard_stats do
			leaderboard_stats[k] = leaderboard_stats_data.LeaderboardStatsData.jsonDecode(leaderboard_stat)
		end

		hydrationContent.leaderboard_stats = leaderboard_stats
	end

	if self.leaderboardStats ~= nil then
		local leaderboard_stats = {}
		for k, leaderboardStat in self.leaderboardStats do
			leaderboard_stats[k] = leaderboard_stats_data.LeaderboardStatsData.jsonDecode(leaderboardStat)
		end

		hydrationContent.leaderboard_stats = leaderboard_stats
	end

	if self.marketplace_asset_user_favorite ~= nil then
		local marketplace_asset_user_favorite = {}
		for k, v2 in self.marketplace_asset_user_favorite do
			marketplace_asset_user_favorite[k] = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.jsonDecode(
				v2
			)
		end

		hydrationContent.marketplace_asset_user_favorite = marketplace_asset_user_favorite
	end

	if self.marketplaceAssetUserFavorite ~= nil then
		local marketplace_asset_user_favorite = {}
		for k, v2 in self.marketplaceAssetUserFavorite do
			marketplace_asset_user_favorite[k] = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.jsonDecode(
				v2
			)
		end

		hydrationContent.marketplace_asset_user_favorite = marketplace_asset_user_favorite
	end

	if self.marketplace_bundle_user_favorite ~= nil then
		local marketplace_bundle_user_favorite = {}
		for k, v2 in self.marketplace_bundle_user_favorite do
			marketplace_bundle_user_favorite[k] = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.jsonDecode(
				v2
			)
		end

		hydrationContent.marketplace_bundle_user_favorite = marketplace_bundle_user_favorite
	end

	if self.marketplaceBundleUserFavorite ~= nil then
		local marketplace_bundle_user_favorite = {}
		for k, v2 in self.marketplaceBundleUserFavorite do
			marketplace_bundle_user_favorite[k] = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.jsonDecode(
				v2
			)
		end

		hydrationContent.marketplace_bundle_user_favorite = marketplace_bundle_user_favorite
	end

	if self.buy_robux_one_time_product ~= nil then
		local buy_robux_one_time_product = {}
		for k, v2 in self.buy_robux_one_time_product do
			buy_robux_one_time_product[k] = buy_robux_product_data.BuyRobuxOneTimeProductData.jsonDecode(
				v2
			)
		end

		hydrationContent.buy_robux_one_time_product = buy_robux_one_time_product
	end

	if self.buyRobuxOneTimeProduct ~= nil then
		local buy_robux_one_time_product = {}
		for k, v2 in self.buyRobuxOneTimeProduct do
			buy_robux_one_time_product[k] = buy_robux_product_data.BuyRobuxOneTimeProductData.jsonDecode(
				v2
			)
		end

		hydrationContent.buy_robux_one_time_product = buy_robux_one_time_product
	end

	if self.buy_robux_subscription_product ~= nil then
		local buy_robux_subscription_product = {}
		for k, v2 in self.buy_robux_subscription_product do
			buy_robux_subscription_product[k] = buy_robux_product_data.BuyRobuxSubscriptionProductData.jsonDecode(
				v2
			)
		end

		hydrationContent.buy_robux_subscription_product = buy_robux_subscription_product
	end

	if self.buyRobuxSubscriptionProduct ~= nil then
		local buy_robux_subscription_product = {}
		for k, v2 in self.buyRobuxSubscriptionProduct do
			buy_robux_subscription_product[k] = buy_robux_product_data.BuyRobuxSubscriptionProductData.jsonDecode(
				v2
			)
		end

		hydrationContent.buy_robux_subscription_product = buy_robux_subscription_product
	end

	if self.buy_robux_pending_transfer ~= nil then
		local buy_robux_pending_transfer = {}
		for k, v2 in self.buy_robux_pending_transfer do
			buy_robux_pending_transfer[k] = buy_robux_pending_transfer_data.BuyRobuxPendingTransferData.jsonDecode(
				v2
			)
		end

		hydrationContent.buy_robux_pending_transfer = buy_robux_pending_transfer
	end

	if self.buyRobuxPendingTransfer ~= nil then
		local buy_robux_pending_transfer = {}
		for k, v2 in self.buyRobuxPendingTransfer do
			buy_robux_pending_transfer[k] = buy_robux_pending_transfer_data.BuyRobuxPendingTransferData.jsonDecode(
				v2
			)
		end

		hydrationContent.buy_robux_pending_transfer = buy_robux_pending_transfer
	end

	if self.buy_robux_bonus_item ~= nil then
		local buy_robux_bonus_item = {}
		for k, v2 in self.buy_robux_bonus_item do
			buy_robux_bonus_item[k] = buy_robux_bonus_item_data.BuyRobuxBonusItemData.jsonDecode(v2)
		end

		hydrationContent.buy_robux_bonus_item = buy_robux_bonus_item
	end

	if self.buyRobuxBonusItem ~= nil then
		local buy_robux_bonus_item = {}
		for k, v2 in self.buyRobuxBonusItem do
			buy_robux_bonus_item[k] = buy_robux_bonus_item_data.BuyRobuxBonusItemData.jsonDecode(v2)
		end

		hydrationContent.buy_robux_bonus_item = buy_robux_bonus_item
	end

	if self.user_library_saved_state ~= nil then
		local user_library_saved_state = {}
		for k, state in self.user_library_saved_state do
			user_library_saved_state[k] = user_library_saved_state_data.UserLibrarySavedStateData.jsonDecode(
				state
			)
		end

		hydrationContent.user_library_saved_state = user_library_saved_state
	end

	if self.userLibrarySavedState ~= nil then
		local user_library_saved_state = {}
		for k, state in self.userLibrarySavedState do
			user_library_saved_state[k] = user_library_saved_state_data.UserLibrarySavedStateData.jsonDecode(
				state
			)
		end

		hydrationContent.user_library_saved_state = user_library_saved_state
	end

	if self.game_pass_vote ~= nil then
		local game_pass_vote = {}
		for k, v2 in self.game_pass_vote do
			game_pass_vote[k] = vote_data.VoteData.jsonDecode(v2)
		end

		hydrationContent.game_pass_vote = game_pass_vote
	end

	if self.gamePassVote ~= nil then
		local game_pass_vote = {}
		for k, v2 in self.gamePassVote do
			game_pass_vote[k] = vote_data.VoteData.jsonDecode(v2)
		end

		hydrationContent.game_pass_vote = game_pass_vote
	end

	return hydrationContent
end

HydrationContent.descriptor = {
	name = "HydrationContent",
	fullName = "roblox.apppageplatform.shared.v1beta1.HydrationContent",
}

v.HydrationContent = HydrationContent

typeRegistry.default:register(v.HydrationContent)

local HydrationContent_BadgeEntry = {}
HydrationContent_BadgeEntry.__index = HydrationContent_BadgeEntry

function HydrationContent_BadgeEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_BadgeEntry)
end

function HydrationContent_BadgeEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_BadgeEntry.decode(buf: buffer)
	local hydrationContent_BadgeEntry = HydrationContent_BadgeEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BadgeEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BadgeEntry.value = badge_data.BadgeData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_BadgeEntry
end

function HydrationContent_BadgeEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_BadgeEntry:jsonDecode()
	local hydrationContent_BadgeEntry = HydrationContent_BadgeEntry.new()

	if self.key ~= nil then
		hydrationContent_BadgeEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_BadgeEntry.value = badge_data.BadgeData.jsonDecode(self.value)
	end

	return hydrationContent_BadgeEntry
end

HydrationContent_BadgeEntry.descriptor = {
	name = "HydrationContent_BadgeEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.BadgeEntry",
}

v.HydrationContent_BadgeEntry = HydrationContent_BadgeEntry

typeRegistry.default:register(v.HydrationContent_BadgeEntry)

local HydrationContent_UniverseEntry = {}
HydrationContent_UniverseEntry.__index = HydrationContent_UniverseEntry

function HydrationContent_UniverseEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniverseEntry)
end

function HydrationContent_UniverseEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniverseEntry.decode(buf: buffer)
	local hydrationContent_UniverseEntry = HydrationContent_UniverseEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseEntry.value = universe_data.UniverseData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniverseEntry
end

function HydrationContent_UniverseEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniverseEntry:jsonDecode()
	local hydrationContent_UniverseEntry = HydrationContent_UniverseEntry.new()

	if self.key ~= nil then
		hydrationContent_UniverseEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniverseEntry.value = universe_data.UniverseData.jsonDecode(self.value)
	end

	return hydrationContent_UniverseEntry
end

HydrationContent_UniverseEntry.descriptor = {
	name = "HydrationContent_UniverseEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseEntry",
}

v.HydrationContent_UniverseEntry = HydrationContent_UniverseEntry

typeRegistry.default:register(v.HydrationContent_UniverseEntry)

local HydrationContent_CreatorEntry = {}
HydrationContent_CreatorEntry.__index = HydrationContent_CreatorEntry

function HydrationContent_CreatorEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_CreatorEntry)
end

function HydrationContent_CreatorEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_CreatorEntry.decode(buf: buffer)
	local hydrationContent_CreatorEntry = HydrationContent_CreatorEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CreatorEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CreatorEntry.value = creator_data.CreatorData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_CreatorEntry
end

function HydrationContent_CreatorEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_CreatorEntry:jsonDecode()
	local hydrationContent_CreatorEntry = HydrationContent_CreatorEntry.new()

	if self.key ~= nil then
		hydrationContent_CreatorEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_CreatorEntry.value = creator_data.CreatorData.jsonDecode(self.value)
	end

	return hydrationContent_CreatorEntry
end

HydrationContent_CreatorEntry.descriptor = {
	name = "HydrationContent_CreatorEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.CreatorEntry",
}

v.HydrationContent_CreatorEntry = HydrationContent_CreatorEntry

typeRegistry.default:register(v.HydrationContent_CreatorEntry)

local HydrationContent_EventEntry = {}
HydrationContent_EventEntry.__index = HydrationContent_EventEntry

function HydrationContent_EventEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_EventEntry)
end

function HydrationContent_EventEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_EventEntry.decode(buf: buffer)
	local hydrationContent_EventEntry = HydrationContent_EventEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_EventEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_EventEntry.value = event_data.EventData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_EventEntry
end

function HydrationContent_EventEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_EventEntry:jsonDecode()
	local hydrationContent_EventEntry = HydrationContent_EventEntry.new()

	if self.key ~= nil then
		hydrationContent_EventEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_EventEntry.value = event_data.EventData.jsonDecode(self.value)
	end

	return hydrationContent_EventEntry
end

HydrationContent_EventEntry.descriptor = {
	name = "HydrationContent_EventEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.EventEntry",
}

v.HydrationContent_EventEntry = HydrationContent_EventEntry

typeRegistry.default:register(v.HydrationContent_EventEntry)

local HydrationContent_SongEntry = {}
HydrationContent_SongEntry.__index = HydrationContent_SongEntry

function HydrationContent_SongEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_SongEntry)
end

function HydrationContent_SongEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_SongEntry.decode(buf: buffer)
	local hydrationContent_SongEntry = HydrationContent_SongEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_SongEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_SongEntry.value = song_data.SongData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_SongEntry
end

function HydrationContent_SongEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_SongEntry:jsonDecode()
	local hydrationContent_SongEntry = HydrationContent_SongEntry.new()

	if self.key ~= nil then
		hydrationContent_SongEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_SongEntry.value = song_data.SongData.jsonDecode(self.value)
	end

	return hydrationContent_SongEntry
end

HydrationContent_SongEntry.descriptor = {
	name = "HydrationContent_SongEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.SongEntry",
}

v.HydrationContent_SongEntry = HydrationContent_SongEntry

typeRegistry.default:register(v.HydrationContent_SongEntry)

local HydrationContent_GamePassEntry = {}
HydrationContent_GamePassEntry.__index = HydrationContent_GamePassEntry

function HydrationContent_GamePassEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_GamePassEntry)
end

function HydrationContent_GamePassEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_GamePassEntry.decode(buf: buffer)
	local hydrationContent_GamePassEntry = HydrationContent_GamePassEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GamePassEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GamePassEntry.value = game_pass_data.GamePassData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_GamePassEntry
end

function HydrationContent_GamePassEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_GamePassEntry:jsonDecode()
	local hydrationContent_GamePassEntry = HydrationContent_GamePassEntry.new()

	if self.key ~= nil then
		hydrationContent_GamePassEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_GamePassEntry.value = game_pass_data.GamePassData.jsonDecode(self.value)
	end

	return hydrationContent_GamePassEntry
end

HydrationContent_GamePassEntry.descriptor = {
	name = "HydrationContent_GamePassEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.GamePassEntry",
}

v.HydrationContent_GamePassEntry = HydrationContent_GamePassEntry

typeRegistry.default:register(v.HydrationContent_GamePassEntry)

local HydrationContent_MediaAssetEntry = {}
HydrationContent_MediaAssetEntry.__index = HydrationContent_MediaAssetEntry

function HydrationContent_MediaAssetEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MediaAssetEntry)
end

function HydrationContent_MediaAssetEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MediaAssetEntry.decode(buf: buffer)
	local hydrationContent_MediaAssetEntry = HydrationContent_MediaAssetEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MediaAssetEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MediaAssetEntry.value = media_asset_data.MediaAssetData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MediaAssetEntry
end

function HydrationContent_MediaAssetEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MediaAssetEntry:jsonDecode()
	local hydrationContent_MediaAssetEntry = HydrationContent_MediaAssetEntry.new()

	if self.key ~= nil then
		hydrationContent_MediaAssetEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MediaAssetEntry.value = media_asset_data.MediaAssetData.jsonDecode(self.value)
	end

	return hydrationContent_MediaAssetEntry
end

HydrationContent_MediaAssetEntry.descriptor = {
	name = "HydrationContent_MediaAssetEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MediaAssetEntry",
}

v.HydrationContent_MediaAssetEntry = HydrationContent_MediaAssetEntry

typeRegistry.default:register(v.HydrationContent_MediaAssetEntry)

local HydrationContent_SocialLinkEntry = {}
HydrationContent_SocialLinkEntry.__index = HydrationContent_SocialLinkEntry

function HydrationContent_SocialLinkEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_SocialLinkEntry)
end

function HydrationContent_SocialLinkEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_SocialLinkEntry.decode(buf: buffer)
	local hydrationContent_SocialLinkEntry = HydrationContent_SocialLinkEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_SocialLinkEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_SocialLinkEntry.value = social_link_data.SocialLinkData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_SocialLinkEntry
end

function HydrationContent_SocialLinkEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_SocialLinkEntry:jsonDecode()
	local hydrationContent_SocialLinkEntry = HydrationContent_SocialLinkEntry.new()

	if self.key ~= nil then
		hydrationContent_SocialLinkEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_SocialLinkEntry.value = social_link_data.SocialLinkData.jsonDecode(self.value)
	end

	return hydrationContent_SocialLinkEntry
end

HydrationContent_SocialLinkEntry.descriptor = {
	name = "HydrationContent_SocialLinkEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.SocialLinkEntry",
}

v.HydrationContent_SocialLinkEntry = HydrationContent_SocialLinkEntry

typeRegistry.default:register(v.HydrationContent_SocialLinkEntry)

local HydrationContent_GameDeveloperProductEntry = {}
HydrationContent_GameDeveloperProductEntry.__index = HydrationContent_GameDeveloperProductEntry

function HydrationContent_GameDeveloperProductEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_GameDeveloperProductEntry)
end

function HydrationContent_GameDeveloperProductEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_GameDeveloperProductEntry.decode(buf: buffer)
	local hydrationContent_GameDeveloperProductEntry = HydrationContent_GameDeveloperProductEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GameDeveloperProductEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GameDeveloperProductEntry.value = game_developer_product_data.GameDeveloperProductData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_GameDeveloperProductEntry
end

function HydrationContent_GameDeveloperProductEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_GameDeveloperProductEntry:jsonDecode()
	local hydrationContent_GameDeveloperProductEntry = HydrationContent_GameDeveloperProductEntry.new()

	if self.key ~= nil then
		hydrationContent_GameDeveloperProductEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_GameDeveloperProductEntry.value = game_developer_product_data.GameDeveloperProductData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_GameDeveloperProductEntry
end

HydrationContent_GameDeveloperProductEntry.descriptor = {
	name = "HydrationContent_GameDeveloperProductEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.GameDeveloperProductEntry",
}

v.HydrationContent_GameDeveloperProductEntry = HydrationContent_GameDeveloperProductEntry

typeRegistry.default:register(v.HydrationContent_GameDeveloperProductEntry)

local HydrationContent_GameSubscriptionEntry = {}
HydrationContent_GameSubscriptionEntry.__index = HydrationContent_GameSubscriptionEntry

function HydrationContent_GameSubscriptionEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_GameSubscriptionEntry)
end

function HydrationContent_GameSubscriptionEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_GameSubscriptionEntry.decode(buf: buffer)
	local hydrationContent_GameSubscriptionEntry = HydrationContent_GameSubscriptionEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GameSubscriptionEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GameSubscriptionEntry.value = game_subscription_data.GameSubscriptionData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_GameSubscriptionEntry
end

function HydrationContent_GameSubscriptionEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_GameSubscriptionEntry:jsonDecode()
	local hydrationContent_GameSubscriptionEntry = HydrationContent_GameSubscriptionEntry.new()

	if self.key ~= nil then
		hydrationContent_GameSubscriptionEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_GameSubscriptionEntry.value = game_subscription_data.GameSubscriptionData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_GameSubscriptionEntry
end

HydrationContent_GameSubscriptionEntry.descriptor = {
	name = "HydrationContent_GameSubscriptionEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.GameSubscriptionEntry",
}

v.HydrationContent_GameSubscriptionEntry = HydrationContent_GameSubscriptionEntry

typeRegistry.default:register(v.HydrationContent_GameSubscriptionEntry)

local HydrationContent_MarketplaceCatalogCategoryEntry = {}
HydrationContent_MarketplaceCatalogCategoryEntry.__index = HydrationContent_MarketplaceCatalogCategoryEntry

function HydrationContent_MarketplaceCatalogCategoryEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MarketplaceCatalogCategoryEntry)
end

function HydrationContent_MarketplaceCatalogCategoryEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MarketplaceCatalogCategoryEntry.decode(buf: buffer)
	local hydrationContent_MarketplaceCatalogCategoryEntry = HydrationContent_MarketplaceCatalogCategoryEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceCatalogCategoryEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceCatalogCategoryEntry.value = marketplace_catalog_category_data.MarketplaceCatalogCategoryData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MarketplaceCatalogCategoryEntry
end

function HydrationContent_MarketplaceCatalogCategoryEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MarketplaceCatalogCategoryEntry:jsonDecode()
	local hydrationContent_MarketplaceCatalogCategoryEntry = HydrationContent_MarketplaceCatalogCategoryEntry.new()

	if self.key ~= nil then
		hydrationContent_MarketplaceCatalogCategoryEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MarketplaceCatalogCategoryEntry.value = marketplace_catalog_category_data.MarketplaceCatalogCategoryData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_MarketplaceCatalogCategoryEntry
end

HydrationContent_MarketplaceCatalogCategoryEntry.descriptor = {
	name = "HydrationContent_MarketplaceCatalogCategoryEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceCatalogCategoryEntry",
}

v.HydrationContent_MarketplaceCatalogCategoryEntry = HydrationContent_MarketplaceCatalogCategoryEntry

typeRegistry.default:register(v.HydrationContent_MarketplaceCatalogCategoryEntry)

local HydrationContent_MarketplaceAssetEntry = {}
HydrationContent_MarketplaceAssetEntry.__index = HydrationContent_MarketplaceAssetEntry

function HydrationContent_MarketplaceAssetEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MarketplaceAssetEntry)
end

function HydrationContent_MarketplaceAssetEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MarketplaceAssetEntry.decode(buf: buffer)
	local hydrationContent_MarketplaceAssetEntry = HydrationContent_MarketplaceAssetEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceAssetEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceAssetEntry.value = marketplace_asset_data.MarketplaceAssetData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MarketplaceAssetEntry
end

function HydrationContent_MarketplaceAssetEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MarketplaceAssetEntry:jsonDecode()
	local hydrationContent_MarketplaceAssetEntry = HydrationContent_MarketplaceAssetEntry.new()

	if self.key ~= nil then
		hydrationContent_MarketplaceAssetEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MarketplaceAssetEntry.value = marketplace_asset_data.MarketplaceAssetData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_MarketplaceAssetEntry
end

HydrationContent_MarketplaceAssetEntry.descriptor = {
	name = "HydrationContent_MarketplaceAssetEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceAssetEntry",
}

v.HydrationContent_MarketplaceAssetEntry = HydrationContent_MarketplaceAssetEntry

typeRegistry.default:register(v.HydrationContent_MarketplaceAssetEntry)

local HydrationContent_MarketplaceBundleEntry = {}
HydrationContent_MarketplaceBundleEntry.__index = HydrationContent_MarketplaceBundleEntry

function HydrationContent_MarketplaceBundleEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MarketplaceBundleEntry)
end

function HydrationContent_MarketplaceBundleEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MarketplaceBundleEntry.decode(buf: buffer)
	local hydrationContent_MarketplaceBundleEntry = HydrationContent_MarketplaceBundleEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceBundleEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceBundleEntry.value = marketplace_bundle_data.MarketplaceBundleData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MarketplaceBundleEntry
end

function HydrationContent_MarketplaceBundleEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MarketplaceBundleEntry:jsonDecode()
	local hydrationContent_MarketplaceBundleEntry = HydrationContent_MarketplaceBundleEntry.new()

	if self.key ~= nil then
		hydrationContent_MarketplaceBundleEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MarketplaceBundleEntry.value = marketplace_bundle_data.MarketplaceBundleData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_MarketplaceBundleEntry
end

HydrationContent_MarketplaceBundleEntry.descriptor = {
	name = "HydrationContent_MarketplaceBundleEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceBundleEntry",
}

v.HydrationContent_MarketplaceBundleEntry = HydrationContent_MarketplaceBundleEntry

typeRegistry.default:register(v.HydrationContent_MarketplaceBundleEntry)

local HydrationContent_MarketplaceLookEntry = {}
HydrationContent_MarketplaceLookEntry.__index = HydrationContent_MarketplaceLookEntry

function HydrationContent_MarketplaceLookEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MarketplaceLookEntry)
end

function HydrationContent_MarketplaceLookEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MarketplaceLookEntry.decode(buf: buffer)
	local hydrationContent_MarketplaceLookEntry = HydrationContent_MarketplaceLookEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceLookEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceLookEntry.value = marketplace_look_data.MarketplaceLookData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MarketplaceLookEntry
end

function HydrationContent_MarketplaceLookEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MarketplaceLookEntry:jsonDecode()
	local hydrationContent_MarketplaceLookEntry = HydrationContent_MarketplaceLookEntry.new()

	if self.key ~= nil then
		hydrationContent_MarketplaceLookEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MarketplaceLookEntry.value = marketplace_look_data.MarketplaceLookData.jsonDecode(self.value)
	end

	return hydrationContent_MarketplaceLookEntry
end

HydrationContent_MarketplaceLookEntry.descriptor = {
	name = "HydrationContent_MarketplaceLookEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceLookEntry",
}

v.HydrationContent_MarketplaceLookEntry = HydrationContent_MarketplaceLookEntry

typeRegistry.default:register(v.HydrationContent_MarketplaceLookEntry)

local HydrationContent_CatalogSortEntry = {}
HydrationContent_CatalogSortEntry.__index = HydrationContent_CatalogSortEntry

function HydrationContent_CatalogSortEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_CatalogSortEntry)
end

function HydrationContent_CatalogSortEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_CatalogSortEntry.decode(buf: buffer)
	local hydrationContent_CatalogSortEntry = HydrationContent_CatalogSortEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CatalogSortEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CatalogSortEntry.value = catalog_sort_data.CatalogSortData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_CatalogSortEntry
end

function HydrationContent_CatalogSortEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_CatalogSortEntry:jsonDecode()
	local hydrationContent_CatalogSortEntry = HydrationContent_CatalogSortEntry.new()

	if self.key ~= nil then
		hydrationContent_CatalogSortEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_CatalogSortEntry.value = catalog_sort_data.CatalogSortData.jsonDecode(self.value)
	end

	return hydrationContent_CatalogSortEntry
end

HydrationContent_CatalogSortEntry.descriptor = {
	name = "HydrationContent_CatalogSortEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.CatalogSortEntry",
}

v.HydrationContent_CatalogSortEntry = HydrationContent_CatalogSortEntry

typeRegistry.default:register(v.HydrationContent_CatalogSortEntry)

local HydrationContent_AgeRecommendationEntry = {}
HydrationContent_AgeRecommendationEntry.__index = HydrationContent_AgeRecommendationEntry

function HydrationContent_AgeRecommendationEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_AgeRecommendationEntry)
end

function HydrationContent_AgeRecommendationEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_AgeRecommendationEntry.decode(buf: buffer)
	local hydrationContent_AgeRecommendationEntry = HydrationContent_AgeRecommendationEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_AgeRecommendationEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_AgeRecommendationEntry.value = age_recommendation_data.AgeRecommendationData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_AgeRecommendationEntry
end

function HydrationContent_AgeRecommendationEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_AgeRecommendationEntry:jsonDecode()
	local hydrationContent_AgeRecommendationEntry = HydrationContent_AgeRecommendationEntry.new()

	if self.key ~= nil then
		hydrationContent_AgeRecommendationEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_AgeRecommendationEntry.value = age_recommendation_data.AgeRecommendationData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_AgeRecommendationEntry
end

HydrationContent_AgeRecommendationEntry.descriptor = {
	name = "HydrationContent_AgeRecommendationEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.AgeRecommendationEntry",
}

v.HydrationContent_AgeRecommendationEntry = HydrationContent_AgeRecommendationEntry

typeRegistry.default:register(v.HydrationContent_AgeRecommendationEntry)

local HydrationContent_UniverseUserFollowEntry = {}
HydrationContent_UniverseUserFollowEntry.__index = HydrationContent_UniverseUserFollowEntry

function HydrationContent_UniverseUserFollowEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniverseUserFollowEntry)
end

function HydrationContent_UniverseUserFollowEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniverseUserFollowEntry.decode(buf: buffer)
	local hydrationContent_UniverseUserFollowEntry = HydrationContent_UniverseUserFollowEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserFollowEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserFollowEntry.value = universe_user_follow_data.UniverseUserFollowData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniverseUserFollowEntry
end

function HydrationContent_UniverseUserFollowEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniverseUserFollowEntry:jsonDecode()
	local hydrationContent_UniverseUserFollowEntry = HydrationContent_UniverseUserFollowEntry.new()

	if self.key ~= nil then
		hydrationContent_UniverseUserFollowEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniverseUserFollowEntry.value = universe_user_follow_data.UniverseUserFollowData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UniverseUserFollowEntry
end

HydrationContent_UniverseUserFollowEntry.descriptor = {
	name = "HydrationContent_UniverseUserFollowEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserFollowEntry",
}

v.HydrationContent_UniverseUserFollowEntry = HydrationContent_UniverseUserFollowEntry

typeRegistry.default:register(v.HydrationContent_UniverseUserFollowEntry)

local HydrationContent_UniverseUserVoteEntry = {}
HydrationContent_UniverseUserVoteEntry.__index = HydrationContent_UniverseUserVoteEntry

function HydrationContent_UniverseUserVoteEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniverseUserVoteEntry)
end

function HydrationContent_UniverseUserVoteEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniverseUserVoteEntry.decode(buf: buffer)
	local hydrationContent_UniverseUserVoteEntry = HydrationContent_UniverseUserVoteEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserVoteEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserVoteEntry.value = universe_user_vote_data.UniverseUserVoteData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniverseUserVoteEntry
end

function HydrationContent_UniverseUserVoteEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniverseUserVoteEntry:jsonDecode()
	local hydrationContent_UniverseUserVoteEntry = HydrationContent_UniverseUserVoteEntry.new()

	if self.key ~= nil then
		hydrationContent_UniverseUserVoteEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniverseUserVoteEntry.value = universe_user_vote_data.UniverseUserVoteData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UniverseUserVoteEntry
end

HydrationContent_UniverseUserVoteEntry.descriptor = {
	name = "HydrationContent_UniverseUserVoteEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserVoteEntry",
}

v.HydrationContent_UniverseUserVoteEntry = HydrationContent_UniverseUserVoteEntry

typeRegistry.default:register(v.HydrationContent_UniverseUserVoteEntry)

local HydrationContent_UserProfileEntry = {}
HydrationContent_UserProfileEntry.__index = HydrationContent_UserProfileEntry

function HydrationContent_UserProfileEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UserProfileEntry)
end

function HydrationContent_UserProfileEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UserProfileEntry.decode(buf: buffer)
	local hydrationContent_UserProfileEntry = HydrationContent_UserProfileEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UserProfileEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UserProfileEntry.value = user_profile_data.UserProfileData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UserProfileEntry
end

function HydrationContent_UserProfileEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UserProfileEntry:jsonDecode()
	local hydrationContent_UserProfileEntry = HydrationContent_UserProfileEntry.new()

	if self.key ~= nil then
		hydrationContent_UserProfileEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UserProfileEntry.value = user_profile_data.UserProfileData.jsonDecode(self.value)
	end

	return hydrationContent_UserProfileEntry
end

HydrationContent_UserProfileEntry.descriptor = {
	name = "HydrationContent_UserProfileEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UserProfileEntry",
}

v.HydrationContent_UserProfileEntry = HydrationContent_UserProfileEntry

typeRegistry.default:register(v.HydrationContent_UserProfileEntry)

local HydrationContent_UniverseUserFavoriteEntry = {}
HydrationContent_UniverseUserFavoriteEntry.__index = HydrationContent_UniverseUserFavoriteEntry

function HydrationContent_UniverseUserFavoriteEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniverseUserFavoriteEntry)
end

function HydrationContent_UniverseUserFavoriteEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniverseUserFavoriteEntry.decode(buf: buffer)
	local hydrationContent_UniverseUserFavoriteEntry = HydrationContent_UniverseUserFavoriteEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserFavoriteEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserFavoriteEntry.value = universe_user_favorite_data.UniverseUserFavoriteData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniverseUserFavoriteEntry
end

function HydrationContent_UniverseUserFavoriteEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniverseUserFavoriteEntry:jsonDecode()
	local hydrationContent_UniverseUserFavoriteEntry = HydrationContent_UniverseUserFavoriteEntry.new()

	if self.key ~= nil then
		hydrationContent_UniverseUserFavoriteEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniverseUserFavoriteEntry.value = universe_user_favorite_data.UniverseUserFavoriteData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UniverseUserFavoriteEntry
end

HydrationContent_UniverseUserFavoriteEntry.descriptor = {
	name = "HydrationContent_UniverseUserFavoriteEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserFavoriteEntry",
}

v.HydrationContent_UniverseUserFavoriteEntry = HydrationContent_UniverseUserFavoriteEntry

typeRegistry.default:register(v.HydrationContent_UniverseUserFavoriteEntry)

local HydrationContent_PlayabilityEntry = {}
HydrationContent_PlayabilityEntry.__index = HydrationContent_PlayabilityEntry

function HydrationContent_PlayabilityEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_PlayabilityEntry)
end

function HydrationContent_PlayabilityEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_PlayabilityEntry.decode(buf: buffer)
	local hydrationContent_PlayabilityEntry = HydrationContent_PlayabilityEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_PlayabilityEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_PlayabilityEntry.value = playability_data.PlayabilityData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_PlayabilityEntry
end

function HydrationContent_PlayabilityEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_PlayabilityEntry:jsonDecode()
	local hydrationContent_PlayabilityEntry = HydrationContent_PlayabilityEntry.new()

	if self.key ~= nil then
		hydrationContent_PlayabilityEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_PlayabilityEntry.value = playability_data.PlayabilityData.jsonDecode(self.value)
	end

	return hydrationContent_PlayabilityEntry
end

HydrationContent_PlayabilityEntry.descriptor = {
	name = "HydrationContent_PlayabilityEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.PlayabilityEntry",
}

v.HydrationContent_PlayabilityEntry = HydrationContent_PlayabilityEntry

typeRegistry.default:register(v.HydrationContent_PlayabilityEntry)

local HydrationContent_UniverseUserFollowLimitEntry = {}
HydrationContent_UniverseUserFollowLimitEntry.__index = HydrationContent_UniverseUserFollowLimitEntry

function HydrationContent_UniverseUserFollowLimitEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniverseUserFollowLimitEntry)
end

function HydrationContent_UniverseUserFollowLimitEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniverseUserFollowLimitEntry.decode(buf: buffer)
	local hydrationContent_UniverseUserFollowLimitEntry = HydrationContent_UniverseUserFollowLimitEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserFollowLimitEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserFollowLimitEntry.value = universe_user_follow_limit_data.UniverseUserFollowLimitData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniverseUserFollowLimitEntry
end

function HydrationContent_UniverseUserFollowLimitEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniverseUserFollowLimitEntry:jsonDecode()
	local hydrationContent_UniverseUserFollowLimitEntry = HydrationContent_UniverseUserFollowLimitEntry.new()

	if self.key ~= nil then
		hydrationContent_UniverseUserFollowLimitEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniverseUserFollowLimitEntry.value = universe_user_follow_limit_data.UniverseUserFollowLimitData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UniverseUserFollowLimitEntry
end

HydrationContent_UniverseUserFollowLimitEntry.descriptor = {
	name = "HydrationContent_UniverseUserFollowLimitEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserFollowLimitEntry",
}

v.HydrationContent_UniverseUserFollowLimitEntry = HydrationContent_UniverseUserFollowLimitEntry

typeRegistry.default:register(v.HydrationContent_UniverseUserFollowLimitEntry)

local HydrationContent_UniverseUserVoteFeedbackMetadataEntry = {}
HydrationContent_UniverseUserVoteFeedbackMetadataEntry.__index = HydrationContent_UniverseUserVoteFeedbackMetadataEntry

function HydrationContent_UniverseUserVoteFeedbackMetadataEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniverseUserVoteFeedbackMetadataEntry)
end

function HydrationContent_UniverseUserVoteFeedbackMetadataEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniverseUserVoteFeedbackMetadataEntry.decode(buf: buffer)
	local hydrationContent_UniverseUserVoteFeedbackMetadataEntry = HydrationContent_UniverseUserVoteFeedbackMetadataEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserVoteFeedbackMetadataEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniverseUserVoteFeedbackMetadataEntry.value = universe_user_vote_feedback_metadata_data.UniverseUserVoteFeedbackMetadataData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniverseUserVoteFeedbackMetadataEntry
end

function HydrationContent_UniverseUserVoteFeedbackMetadataEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniverseUserVoteFeedbackMetadataEntry:jsonDecode()
	local hydrationContent_UniverseUserVoteFeedbackMetadataEntry = HydrationContent_UniverseUserVoteFeedbackMetadataEntry.new()

	if self.key ~= nil then
		hydrationContent_UniverseUserVoteFeedbackMetadataEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniverseUserVoteFeedbackMetadataEntry.value = universe_user_vote_feedback_metadata_data.UniverseUserVoteFeedbackMetadataData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UniverseUserVoteFeedbackMetadataEntry
end

HydrationContent_UniverseUserVoteFeedbackMetadataEntry.descriptor = {
	name = "HydrationContent_UniverseUserVoteFeedbackMetadataEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniverseUserVoteFeedbackMetadataEntry",
}

v.HydrationContent_UniverseUserVoteFeedbackMetadataEntry = HydrationContent_UniverseUserVoteFeedbackMetadataEntry

typeRegistry.default:register(v.HydrationContent_UniverseUserVoteFeedbackMetadataEntry)

local HydrationContent_MomentEntry = {}
HydrationContent_MomentEntry.__index = HydrationContent_MomentEntry

function HydrationContent_MomentEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MomentEntry)
end

function HydrationContent_MomentEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MomentEntry.decode(buf: buffer)
	local hydrationContent_MomentEntry = HydrationContent_MomentEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MomentEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MomentEntry.value = moment_data.MomentData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MomentEntry
end

function HydrationContent_MomentEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MomentEntry:jsonDecode()
	local hydrationContent_MomentEntry = HydrationContent_MomentEntry.new()

	if self.key ~= nil then
		hydrationContent_MomentEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MomentEntry.value = moment_data.MomentData.jsonDecode(self.value)
	end

	return hydrationContent_MomentEntry
end

HydrationContent_MomentEntry.descriptor = {
	name = "HydrationContent_MomentEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MomentEntry",
}

v.HydrationContent_MomentEntry = HydrationContent_MomentEntry

typeRegistry.default:register(v.HydrationContent_MomentEntry)

local HydrationContent_CommunityEntry = {}
HydrationContent_CommunityEntry.__index = HydrationContent_CommunityEntry

function HydrationContent_CommunityEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_CommunityEntry)
end

function HydrationContent_CommunityEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_CommunityEntry.decode(buf: buffer)
	local hydrationContent_CommunityEntry = HydrationContent_CommunityEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CommunityEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CommunityEntry.value = community_data.CommunityData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_CommunityEntry
end

function HydrationContent_CommunityEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_CommunityEntry:jsonDecode()
	local hydrationContent_CommunityEntry = HydrationContent_CommunityEntry.new()

	if self.key ~= nil then
		hydrationContent_CommunityEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_CommunityEntry.value = community_data.CommunityData.jsonDecode(self.value)
	end

	return hydrationContent_CommunityEntry
end

HydrationContent_CommunityEntry.descriptor = {
	name = "HydrationContent_CommunityEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.CommunityEntry",
}

v.HydrationContent_CommunityEntry = HydrationContent_CommunityEntry

typeRegistry.default:register(v.HydrationContent_CommunityEntry)

local HydrationContent_CommunityUserMembershipEntry = {}
HydrationContent_CommunityUserMembershipEntry.__index = HydrationContent_CommunityUserMembershipEntry

function HydrationContent_CommunityUserMembershipEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_CommunityUserMembershipEntry)
end

function HydrationContent_CommunityUserMembershipEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_CommunityUserMembershipEntry.decode(buf: buffer)
	local hydrationContent_CommunityUserMembershipEntry = HydrationContent_CommunityUserMembershipEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CommunityUserMembershipEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CommunityUserMembershipEntry.value = community_user_membership_data.CommunityUserMembershipData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_CommunityUserMembershipEntry
end

function HydrationContent_CommunityUserMembershipEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_CommunityUserMembershipEntry:jsonDecode()
	local hydrationContent_CommunityUserMembershipEntry = HydrationContent_CommunityUserMembershipEntry.new()

	if self.key ~= nil then
		hydrationContent_CommunityUserMembershipEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_CommunityUserMembershipEntry.value = community_user_membership_data.CommunityUserMembershipData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_CommunityUserMembershipEntry
end

HydrationContent_CommunityUserMembershipEntry.descriptor = {
	name = "HydrationContent_CommunityUserMembershipEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.CommunityUserMembershipEntry",
}

v.HydrationContent_CommunityUserMembershipEntry = HydrationContent_CommunityUserMembershipEntry

typeRegistry.default:register(v.HydrationContent_CommunityUserMembershipEntry)

local HydrationContent_FriendRecommendationEntry = {}
HydrationContent_FriendRecommendationEntry.__index = HydrationContent_FriendRecommendationEntry

function HydrationContent_FriendRecommendationEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_FriendRecommendationEntry)
end

function HydrationContent_FriendRecommendationEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_FriendRecommendationEntry.decode(buf: buffer)
	local hydrationContent_FriendRecommendationEntry = HydrationContent_FriendRecommendationEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_FriendRecommendationEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_FriendRecommendationEntry.value = friend_recommendation_data.FriendRecommendationData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_FriendRecommendationEntry
end

function HydrationContent_FriendRecommendationEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_FriendRecommendationEntry:jsonDecode()
	local hydrationContent_FriendRecommendationEntry = HydrationContent_FriendRecommendationEntry.new()

	if self.key ~= nil then
		hydrationContent_FriendRecommendationEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_FriendRecommendationEntry.value = friend_recommendation_data.FriendRecommendationData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_FriendRecommendationEntry
end

HydrationContent_FriendRecommendationEntry.descriptor = {
	name = "HydrationContent_FriendRecommendationEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.FriendRecommendationEntry",
}

v.HydrationContent_FriendRecommendationEntry = HydrationContent_FriendRecommendationEntry

typeRegistry.default:register(v.HydrationContent_FriendRecommendationEntry)

local HydrationContent_UniversePrivateServerEntry = {}
HydrationContent_UniversePrivateServerEntry.__index = HydrationContent_UniversePrivateServerEntry

function HydrationContent_UniversePrivateServerEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UniversePrivateServerEntry)
end

function HydrationContent_UniversePrivateServerEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UniversePrivateServerEntry.decode(buf: buffer)
	local hydrationContent_UniversePrivateServerEntry = HydrationContent_UniversePrivateServerEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniversePrivateServerEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UniversePrivateServerEntry.value = universe_private_server_data.UniversePrivateServerData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UniversePrivateServerEntry
end

function HydrationContent_UniversePrivateServerEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UniversePrivateServerEntry:jsonDecode()
	local hydrationContent_UniversePrivateServerEntry = HydrationContent_UniversePrivateServerEntry.new()

	if self.key ~= nil then
		hydrationContent_UniversePrivateServerEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UniversePrivateServerEntry.value = universe_private_server_data.UniversePrivateServerData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UniversePrivateServerEntry
end

HydrationContent_UniversePrivateServerEntry.descriptor = {
	name = "HydrationContent_UniversePrivateServerEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UniversePrivateServerEntry",
}

v.HydrationContent_UniversePrivateServerEntry = HydrationContent_UniversePrivateServerEntry

typeRegistry.default:register(v.HydrationContent_UniversePrivateServerEntry)

local HydrationContent_NotificationBadgeEntry = {}
HydrationContent_NotificationBadgeEntry.__index = HydrationContent_NotificationBadgeEntry

function HydrationContent_NotificationBadgeEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_NotificationBadgeEntry)
end

function HydrationContent_NotificationBadgeEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_NotificationBadgeEntry.decode(buf: buffer)
	local hydrationContent_NotificationBadgeEntry = HydrationContent_NotificationBadgeEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_NotificationBadgeEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_NotificationBadgeEntry.value = notification_badge_data.NotificationBadgeData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_NotificationBadgeEntry
end

function HydrationContent_NotificationBadgeEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_NotificationBadgeEntry:jsonDecode()
	local hydrationContent_NotificationBadgeEntry = HydrationContent_NotificationBadgeEntry.new()

	if self.key ~= nil then
		hydrationContent_NotificationBadgeEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_NotificationBadgeEntry.value = notification_badge_data.NotificationBadgeData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_NotificationBadgeEntry
end

HydrationContent_NotificationBadgeEntry.descriptor = {
	name = "HydrationContent_NotificationBadgeEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.NotificationBadgeEntry",
}

v.HydrationContent_NotificationBadgeEntry = HydrationContent_NotificationBadgeEntry

typeRegistry.default:register(v.HydrationContent_NotificationBadgeEntry)

local HydrationContent_CollectibleItemEntry = {}
HydrationContent_CollectibleItemEntry.__index = HydrationContent_CollectibleItemEntry

function HydrationContent_CollectibleItemEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_CollectibleItemEntry)
end

function HydrationContent_CollectibleItemEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_CollectibleItemEntry.decode(buf: buffer)
	local hydrationContent_CollectibleItemEntry = HydrationContent_CollectibleItemEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CollectibleItemEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_CollectibleItemEntry.value = collectible_item_data.CollectibleItemData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_CollectibleItemEntry
end

function HydrationContent_CollectibleItemEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_CollectibleItemEntry:jsonDecode()
	local hydrationContent_CollectibleItemEntry = HydrationContent_CollectibleItemEntry.new()

	if self.key ~= nil then
		hydrationContent_CollectibleItemEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_CollectibleItemEntry.value = collectible_item_data.CollectibleItemData.jsonDecode(self.value)
	end

	return hydrationContent_CollectibleItemEntry
end

HydrationContent_CollectibleItemEntry.descriptor = {
	name = "HydrationContent_CollectibleItemEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.CollectibleItemEntry",
}

v.HydrationContent_CollectibleItemEntry = HydrationContent_CollectibleItemEntry

typeRegistry.default:register(v.HydrationContent_CollectibleItemEntry)

local HydrationContent_LeaderboardStatsEntry = {}
HydrationContent_LeaderboardStatsEntry.__index = HydrationContent_LeaderboardStatsEntry

function HydrationContent_LeaderboardStatsEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_LeaderboardStatsEntry)
end

function HydrationContent_LeaderboardStatsEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_LeaderboardStatsEntry.decode(buf: buffer)
	local hydrationContent_LeaderboardStatsEntry = HydrationContent_LeaderboardStatsEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_LeaderboardStatsEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_LeaderboardStatsEntry.value = leaderboard_stats_data.LeaderboardStatsData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_LeaderboardStatsEntry
end

function HydrationContent_LeaderboardStatsEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_LeaderboardStatsEntry:jsonDecode()
	local hydrationContent_LeaderboardStatsEntry = HydrationContent_LeaderboardStatsEntry.new()

	if self.key ~= nil then
		hydrationContent_LeaderboardStatsEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_LeaderboardStatsEntry.value = leaderboard_stats_data.LeaderboardStatsData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_LeaderboardStatsEntry
end

HydrationContent_LeaderboardStatsEntry.descriptor = {
	name = "HydrationContent_LeaderboardStatsEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.LeaderboardStatsEntry",
}

v.HydrationContent_LeaderboardStatsEntry = HydrationContent_LeaderboardStatsEntry

typeRegistry.default:register(v.HydrationContent_LeaderboardStatsEntry)

local HydrationContent_MarketplaceAssetUserFavoriteEntry = {}
HydrationContent_MarketplaceAssetUserFavoriteEntry.__index = HydrationContent_MarketplaceAssetUserFavoriteEntry

function HydrationContent_MarketplaceAssetUserFavoriteEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MarketplaceAssetUserFavoriteEntry)
end

function HydrationContent_MarketplaceAssetUserFavoriteEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MarketplaceAssetUserFavoriteEntry.decode(buf: buffer)
	local hydrationContent_MarketplaceAssetUserFavoriteEntry = HydrationContent_MarketplaceAssetUserFavoriteEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceAssetUserFavoriteEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceAssetUserFavoriteEntry.value = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MarketplaceAssetUserFavoriteEntry
end

function HydrationContent_MarketplaceAssetUserFavoriteEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MarketplaceAssetUserFavoriteEntry:jsonDecode()
	local hydrationContent_MarketplaceAssetUserFavoriteEntry = HydrationContent_MarketplaceAssetUserFavoriteEntry.new()

	if self.key ~= nil then
		hydrationContent_MarketplaceAssetUserFavoriteEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MarketplaceAssetUserFavoriteEntry.value = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_MarketplaceAssetUserFavoriteEntry
end

HydrationContent_MarketplaceAssetUserFavoriteEntry.descriptor = {
	name = "HydrationContent_MarketplaceAssetUserFavoriteEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceAssetUserFavoriteEntry",
}

v.HydrationContent_MarketplaceAssetUserFavoriteEntry = HydrationContent_MarketplaceAssetUserFavoriteEntry

typeRegistry.default:register(v.HydrationContent_MarketplaceAssetUserFavoriteEntry)

local HydrationContent_MarketplaceBundleUserFavoriteEntry = {}
HydrationContent_MarketplaceBundleUserFavoriteEntry.__index = HydrationContent_MarketplaceBundleUserFavoriteEntry

function HydrationContent_MarketplaceBundleUserFavoriteEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_MarketplaceBundleUserFavoriteEntry)
end

function HydrationContent_MarketplaceBundleUserFavoriteEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_MarketplaceBundleUserFavoriteEntry.decode(buf: buffer)
	local hydrationContent_MarketplaceBundleUserFavoriteEntry = HydrationContent_MarketplaceBundleUserFavoriteEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceBundleUserFavoriteEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_MarketplaceBundleUserFavoriteEntry.value = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_MarketplaceBundleUserFavoriteEntry
end

function HydrationContent_MarketplaceBundleUserFavoriteEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_MarketplaceBundleUserFavoriteEntry:jsonDecode()
	local hydrationContent_MarketplaceBundleUserFavoriteEntry = HydrationContent_MarketplaceBundleUserFavoriteEntry.new()

	if self.key ~= nil then
		hydrationContent_MarketplaceBundleUserFavoriteEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_MarketplaceBundleUserFavoriteEntry.value = marketplace_item_user_favorite_data.MarketplaceItemUserFavoriteData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_MarketplaceBundleUserFavoriteEntry
end

HydrationContent_MarketplaceBundleUserFavoriteEntry.descriptor = {
	name = "HydrationContent_MarketplaceBundleUserFavoriteEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.MarketplaceBundleUserFavoriteEntry",
}

v.HydrationContent_MarketplaceBundleUserFavoriteEntry = HydrationContent_MarketplaceBundleUserFavoriteEntry

typeRegistry.default:register(v.HydrationContent_MarketplaceBundleUserFavoriteEntry)

local HydrationContent_BuyRobuxOneTimeProductEntry = {}
HydrationContent_BuyRobuxOneTimeProductEntry.__index = HydrationContent_BuyRobuxOneTimeProductEntry

function HydrationContent_BuyRobuxOneTimeProductEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_BuyRobuxOneTimeProductEntry)
end

function HydrationContent_BuyRobuxOneTimeProductEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_BuyRobuxOneTimeProductEntry.decode(buf: buffer)
	local hydrationContent_BuyRobuxOneTimeProductEntry = HydrationContent_BuyRobuxOneTimeProductEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxOneTimeProductEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxOneTimeProductEntry.value = buy_robux_product_data.BuyRobuxOneTimeProductData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_BuyRobuxOneTimeProductEntry
end

function HydrationContent_BuyRobuxOneTimeProductEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_BuyRobuxOneTimeProductEntry:jsonDecode()
	local hydrationContent_BuyRobuxOneTimeProductEntry = HydrationContent_BuyRobuxOneTimeProductEntry.new()

	if self.key ~= nil then
		hydrationContent_BuyRobuxOneTimeProductEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_BuyRobuxOneTimeProductEntry.value = buy_robux_product_data.BuyRobuxOneTimeProductData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_BuyRobuxOneTimeProductEntry
end

HydrationContent_BuyRobuxOneTimeProductEntry.descriptor = {
	name = "HydrationContent_BuyRobuxOneTimeProductEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxOneTimeProductEntry",
}

v.HydrationContent_BuyRobuxOneTimeProductEntry = HydrationContent_BuyRobuxOneTimeProductEntry

typeRegistry.default:register(v.HydrationContent_BuyRobuxOneTimeProductEntry)

local HydrationContent_BuyRobuxSubscriptionProductEntry = {}
HydrationContent_BuyRobuxSubscriptionProductEntry.__index = HydrationContent_BuyRobuxSubscriptionProductEntry

function HydrationContent_BuyRobuxSubscriptionProductEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_BuyRobuxSubscriptionProductEntry)
end

function HydrationContent_BuyRobuxSubscriptionProductEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_BuyRobuxSubscriptionProductEntry.decode(buf: buffer)
	local hydrationContent_BuyRobuxSubscriptionProductEntry = HydrationContent_BuyRobuxSubscriptionProductEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxSubscriptionProductEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxSubscriptionProductEntry.value = buy_robux_product_data.BuyRobuxSubscriptionProductData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_BuyRobuxSubscriptionProductEntry
end

function HydrationContent_BuyRobuxSubscriptionProductEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_BuyRobuxSubscriptionProductEntry:jsonDecode()
	local hydrationContent_BuyRobuxSubscriptionProductEntry = HydrationContent_BuyRobuxSubscriptionProductEntry.new()

	if self.key ~= nil then
		hydrationContent_BuyRobuxSubscriptionProductEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_BuyRobuxSubscriptionProductEntry.value = buy_robux_product_data.BuyRobuxSubscriptionProductData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_BuyRobuxSubscriptionProductEntry
end

HydrationContent_BuyRobuxSubscriptionProductEntry.descriptor = {
	name = "HydrationContent_BuyRobuxSubscriptionProductEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxSubscriptionProductEntry",
}

v.HydrationContent_BuyRobuxSubscriptionProductEntry = HydrationContent_BuyRobuxSubscriptionProductEntry

typeRegistry.default:register(v.HydrationContent_BuyRobuxSubscriptionProductEntry)

local HydrationContent_BuyRobuxPendingTransferEntry = {}
HydrationContent_BuyRobuxPendingTransferEntry.__index = HydrationContent_BuyRobuxPendingTransferEntry

function HydrationContent_BuyRobuxPendingTransferEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_BuyRobuxPendingTransferEntry)
end

function HydrationContent_BuyRobuxPendingTransferEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_BuyRobuxPendingTransferEntry.decode(buf: buffer)
	local hydrationContent_BuyRobuxPendingTransferEntry = HydrationContent_BuyRobuxPendingTransferEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxPendingTransferEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxPendingTransferEntry.value = buy_robux_pending_transfer_data.BuyRobuxPendingTransferData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_BuyRobuxPendingTransferEntry
end

function HydrationContent_BuyRobuxPendingTransferEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_BuyRobuxPendingTransferEntry:jsonDecode()
	local hydrationContent_BuyRobuxPendingTransferEntry = HydrationContent_BuyRobuxPendingTransferEntry.new()

	if self.key ~= nil then
		hydrationContent_BuyRobuxPendingTransferEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_BuyRobuxPendingTransferEntry.value = buy_robux_pending_transfer_data.BuyRobuxPendingTransferData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_BuyRobuxPendingTransferEntry
end

HydrationContent_BuyRobuxPendingTransferEntry.descriptor = {
	name = "HydrationContent_BuyRobuxPendingTransferEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxPendingTransferEntry",
}

v.HydrationContent_BuyRobuxPendingTransferEntry = HydrationContent_BuyRobuxPendingTransferEntry

typeRegistry.default:register(v.HydrationContent_BuyRobuxPendingTransferEntry)

local HydrationContent_BuyRobuxBonusItemEntry = {}
HydrationContent_BuyRobuxBonusItemEntry.__index = HydrationContent_BuyRobuxBonusItemEntry

function HydrationContent_BuyRobuxBonusItemEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_BuyRobuxBonusItemEntry)
end

function HydrationContent_BuyRobuxBonusItemEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_BuyRobuxBonusItemEntry.decode(buf: buffer)
	local hydrationContent_BuyRobuxBonusItemEntry = HydrationContent_BuyRobuxBonusItemEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxBonusItemEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_BuyRobuxBonusItemEntry.value = buy_robux_bonus_item_data.BuyRobuxBonusItemData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_BuyRobuxBonusItemEntry
end

function HydrationContent_BuyRobuxBonusItemEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_BuyRobuxBonusItemEntry:jsonDecode()
	local hydrationContent_BuyRobuxBonusItemEntry = HydrationContent_BuyRobuxBonusItemEntry.new()

	if self.key ~= nil then
		hydrationContent_BuyRobuxBonusItemEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_BuyRobuxBonusItemEntry.value = buy_robux_bonus_item_data.BuyRobuxBonusItemData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_BuyRobuxBonusItemEntry
end

HydrationContent_BuyRobuxBonusItemEntry.descriptor = {
	name = "HydrationContent_BuyRobuxBonusItemEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.BuyRobuxBonusItemEntry",
}

v.HydrationContent_BuyRobuxBonusItemEntry = HydrationContent_BuyRobuxBonusItemEntry

typeRegistry.default:register(v.HydrationContent_BuyRobuxBonusItemEntry)

local HydrationContent_UserLibrarySavedStateEntry = {}
HydrationContent_UserLibrarySavedStateEntry.__index = HydrationContent_UserLibrarySavedStateEntry

function HydrationContent_UserLibrarySavedStateEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_UserLibrarySavedStateEntry)
end

function HydrationContent_UserLibrarySavedStateEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_UserLibrarySavedStateEntry.decode(buf: buffer)
	local hydrationContent_UserLibrarySavedStateEntry = HydrationContent_UserLibrarySavedStateEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UserLibrarySavedStateEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_UserLibrarySavedStateEntry.value = user_library_saved_state_data.UserLibrarySavedStateData.decode(
					buf2
				)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_UserLibrarySavedStateEntry
end

function HydrationContent_UserLibrarySavedStateEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_UserLibrarySavedStateEntry:jsonDecode()
	local hydrationContent_UserLibrarySavedStateEntry = HydrationContent_UserLibrarySavedStateEntry.new()

	if self.key ~= nil then
		hydrationContent_UserLibrarySavedStateEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_UserLibrarySavedStateEntry.value = user_library_saved_state_data.UserLibrarySavedStateData.jsonDecode(
			self.value
		)
	end

	return hydrationContent_UserLibrarySavedStateEntry
end

HydrationContent_UserLibrarySavedStateEntry.descriptor = {
	name = "HydrationContent_UserLibrarySavedStateEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.UserLibrarySavedStateEntry",
}

v.HydrationContent_UserLibrarySavedStateEntry = HydrationContent_UserLibrarySavedStateEntry

typeRegistry.default:register(v.HydrationContent_UserLibrarySavedStateEntry)

local HydrationContent_GamePassVoteEntry = {}
HydrationContent_GamePassVoteEntry.__index = HydrationContent_GamePassVoteEntry

function HydrationContent_GamePassVoteEntry.new(p)
	return setmetatable({
		key = (p == nil or p.key == nil) and "" or p.key,
		value = if p == nil or p.value == nil then nil else p.value,
	}, HydrationContent_GamePassVoteEntry)
end

function HydrationContent_GamePassVoteEntry:encode(): buffer
	local source = buffer.create(0)
	local v2 = 0

	if self.key ~= nil and self.key ~= "" then
		source, v2 = proto.writeTag(source, v2, 1, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeString(source, v2, self.key)
	end

	if self.value ~= nil then
		local buf = self.value:encode()
		source, v2 = proto.writeTag(source, v2, 2, proto.wireTypes.lengthDelimited)
		source, v2 = proto.writeBuffer(source, v2, buf, buffer.len(buf))
	end

	local buf = buffer.create(v2)
	buffer.copy(buf, 0, source, 0, v2)
	return buf
end

function HydrationContent_GamePassVoteEntry.decode(buf: buffer)
	local hydrationContent_GamePassVoteEntry = HydrationContent_GamePassVoteEntry.new()
	local v2 = 0

	while v2 < buffer.len(buf) do
		local tag, v3
		tag, v3, v2 = proto.readTag(buf, v2)

		if v3 == proto.wireTypes.varint then
			local _, v4 = proto.readVarInt(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.lengthDelimited then
			if tag == 1 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GamePassVoteEntry.key = buffer.tostring(buf2)
			elseif tag == 2 then
				local buf2
				buf2, v2 = proto.readBuffer(buf, v2)
				hydrationContent_GamePassVoteEntry.value = vote_data.VoteData.decode(buf2)
			else
				local varInt
				varInt, v2 = proto.readVarInt(buf, v2)

				v2 += varInt
			end
		elseif v3 == proto.wireTypes.i32 then
			local _, v4 = proto.readFixed32(buf, v2)
			v2 = v4
		elseif v3 == proto.wireTypes.i64 then
			local _, v4 = proto.readFixed64(buf, v2)
			v2 = v4
		else
			error("Unsupported wire type: " .. v3)
		end
	end

	return hydrationContent_GamePassVoteEntry
end

function HydrationContent_GamePassVoteEntry:jsonEncode()
	local v2 = {}

	if self.key ~= nil and self.key ~= "" then
		v2.key = self.key
	end

	if self.value ~= nil then
		v2.value = self.value:jsonEncode()
	end

	return v2
end

function HydrationContent_GamePassVoteEntry:jsonDecode()
	local hydrationContent_GamePassVoteEntry = HydrationContent_GamePassVoteEntry.new()

	if self.key ~= nil then
		hydrationContent_GamePassVoteEntry.key = self.key
	end

	if self.value ~= nil then
		hydrationContent_GamePassVoteEntry.value = vote_data.VoteData.jsonDecode(self.value)
	end

	return hydrationContent_GamePassVoteEntry
end

HydrationContent_GamePassVoteEntry.descriptor = {
	name = "HydrationContent_GamePassVoteEntry",
	fullName = "roblox.apppageplatform.shared.v1beta1.GamePassVoteEntry",
}

v.HydrationContent_GamePassVoteEntry = HydrationContent_GamePassVoteEntry

typeRegistry.default:register(v.HydrationContent_GamePassVoteEntry)

return { HydrationContent = v.HydrationContent }