local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local UrlBase = require(parent.UrlBuilder).UrlBase

local AdCampaignsTypes = require(script.Parent.AdCampaignsTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local FetchAdCampaigns = {}

local function fetchBillingAccounts(options)
	local fetched = fetch({
		network = options.network,
		method = "GET",
		url = (options.baseUrl or UrlBase.APIS) .. "/ads-management/v1/billing-accounts",
		analyticsKey = "ads-billing-accounts.list",
		decode = function(p)
			local billingAccounts = if type(p) == "table" then p.billingAccounts else nil
			if type(billingAccounts) ~= "table" then
				error("Billing accounts response is missing billingAccounts")
			end
			return billingAccounts
		end,
	})

	return asPromise(fetched)
end

local function mapCampaign(campaign)
	local schedule = campaign.schedule or {}
	return {
		id = campaign.id,
		name = campaign.name,
		status = campaign.status,
		deliveryStatus = campaign.deliveryStatus,
		targetUniverseId = campaign.targetUniverseId,
		schedule = {
			startTime = schedule.startTime,
			durationInDays = if type(schedule.durationInDays) == "number" then schedule.durationInDays else 0,
		},
	}
end

local function fetchAllCampaigns(options)
	local baseUrl = options.baseUrl or UrlBase.APIS

	return Promise.new(function(resolve, reject)
		local mappedCampaigns = {}

		local function fetchPage(kind: string?, depth: number)
			local url = ("%s%s?maxPageSize=%d"):format(baseUrl, "/ads-management/v1/campaigns", 100)
			if kind ~= nil and kind ~= "" then
				url ..= "&pageToken=" .. HttpService:UrlEncode(kind)
			end

			local fetched = fetch({
				network = options.network,
				method = "GET",
				url = url,
				analyticsKey = "ads-campaigns.list",
				decode = function(text)
					return text
				end,
			})

			asPromise(fetched)
				:andThen(function(p)
					local campaigns = if p ~= nil then p.campaigns else nil
					if campaigns ~= nil then
						for _, campaign in campaigns do
							table.insert(mappedCampaigns, mapCampaign(campaign))
						end
					end

					local nextPageToken = if p ~= nil then p.nextPageToken else nil
					if nextPageToken == nil or nextPageToken == "" then
						resolve(mappedCampaigns)
					elseif depth >= 10 then
						reject({ errorMessage = "Ad campaigns pagination exceeded the page limit" })
					else
						fetchPage(nextPageToken, depth + 1)
					end
				end)
				:catch(function(err)
					reject(err)
				end)
		end

		fetchPage(nil, 1)
	end)
end

function FetchAdCampaigns.fetchAdCampaigns(options)
	local options2 = options or {}
	local delay = options2.delay or Promise.delay
	local timeoutSec = options2.timeoutSec or 25

	local promise = fetchBillingAccounts(options2):andThen(function(list)
		if #list == 0 then
			return {}
		end
		return fetchAllCampaigns(options2)
	end)

	local promise2 = delay(timeoutSec):andThen(function()
		return Promise.reject({ errorMessage = "Ad campaigns fetch timed out" })
	end)
	return Promise.race({ promise, promise2 })
end

return FetchAdCampaigns