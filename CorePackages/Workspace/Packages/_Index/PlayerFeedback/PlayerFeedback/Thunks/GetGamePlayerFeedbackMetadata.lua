local PlayerFeedback = script:FindFirstAncestor("PlayerFeedback")
local parent = PlayerFeedback.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch
local GameGetPlayerFeedbackMetadata = require(PlayerFeedback.Utils.GameGetPlayerFeedbackMetadata)
local FeedbackChannel = require(PlayerFeedback.Enums.FeedbackChannel)
local voteStatus = require(parent.GameVotesRodux).Enums.VoteStatus
local t = require(parent.t)
local flaggedMutedError = require(parent.Loggers).flaggedMutedError
local Types = require(PlayerFeedback.Types)

local function fetchKeymapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.asset-review-api.channels" .. p
end

local categoryTypes = {
	[voteStatus.VotedUp] = "Upvote",
	[voteStatus.VotedDown] = "Downvote",
}

local function findCategoryByType(categories, categoryType) -- 1 equivalent call inferred from this helper
	for _, category in ipairs(categories) do
		if category.type == categoryType then
			return category
		end
	end
	return nil
end

local GetGamePlayerFeedbackMetadata = {}

local interface = t.interface({
	capabilities = t.interface({
		can_submit_review = t.boolean,
		can_submit_category_options = t.boolean,
		can_submit_comment = t.boolean,
	}),
	categories = t.array(t.interface({
		type = t.string,
		label = t.string,
		allows_multiple_selections = t.boolean,
		options = t.array(t.interface({
			id = t.string,
			label = t.string,
		})),
	})),
	comment = t.interface({
		label = t.string,
		placeholder_text = t.string,
		minimum_length = t.number,
		maximum_length = t.number,
	}),
	metadata = t.interface({
		disclaimer_label = t.string,
		submit_button_label = t.string,
		form_title_label = t.string,
	}),
})

function GetGamePlayerFeedbackMetadata.Get(p, _: string, rootPlaceId: string, key: string)
	return PerformFetch.Single(fetchKeymapper(rootPlaceId), function(_) -- inferred equivalent call
		return GameGetPlayerFeedbackMetadata(p, FeedbackChannel.ExperienceDiscoveryPage, rootPlaceId):andThen(
			function(p)
				local responseBody = p and p.responseBody
				local success, result = interface(responseBody)
				if not success then
					flaggedMutedError("PlayerFeedbackMetadata", result)
					return Promise.reject({ HttpError = Enum.HttpError.OK })
				end

				local categoryType = categoryTypes[key]
				local category = findCategoryByType(responseBody.categories, categoryType) -- inferred equivalent call
				if category == nil then
					flaggedMutedError(
						"PlayerFeedbackMetadata",
						string.format("Invalid category from player feedback metadata response: %s", categoryType)
					)
					return Promise.reject({ HttpError = Enum.HttpError.OK })
				end

				local v = {
					rootPlaceId = rootPlaceId,
					canSubmitReview = responseBody.capabilities.can_submit_review,
					canSubmitComment = responseBody.capabilities.can_submit_comment,
					categoryType = categoryType,
					category = category,
					comment = responseBody.comment,
					metadata = responseBody.metadata,
				}
				return Promise.resolve(v)
			end,
			function(err)
				return Promise.reject(err)
			end
		)
	end)
end
function GetGamePlayerFeedbackMetadata.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, fetchKeymapper(p2)) -- inferred equivalent call
end

return GetGamePlayerFeedbackMetadata