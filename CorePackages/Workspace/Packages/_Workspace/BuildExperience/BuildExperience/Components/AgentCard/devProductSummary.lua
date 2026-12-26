local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Localization = require(parent.Localization)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local activityLabelHelpers = require(BuildExperience.Components.Chat.activityLabelHelpers)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)

local FFlagCreatorAgentChatMonetizationToolHelpers = require(BuildExperience.Flags.FFlagCreatorAgentChatMonetizationToolHelpers)

local FFlagBuildExperienceMonetizationCardFixes = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationCardFixes)

local LocalizationService = game:GetService("LocalizationService")
local NumberLocalization = Localization.NumberLocalization

local v = {
	title = LocalizationStrings.AGENT_DEV_PRODUCT_TITLE,
	create = LocalizationStrings.AGENT_DEV_PRODUCT_CREATE,
	update = LocalizationStrings.AGENT_DEV_PRODUCT_UPDATE,
	activate = LocalizationStrings.AGENT_DEV_PRODUCT_ACTIVATE,
	deactivate = LocalizationStrings.AGENT_DEV_PRODUCT_DEACTIVATE,
}

local byItemKind = {
	gamePass = {
		title = LocalizationStrings.AGENT_GAME_PASS_TITLE,
		create = LocalizationStrings.AGENT_GAME_PASS_CREATE,
		update = LocalizationStrings.AGENT_GAME_PASS_UPDATE,
		activate = LocalizationStrings.AGENT_GAME_PASS_ACTIVATE,
		deactivate = LocalizationStrings.AGENT_GAME_PASS_DEACTIVATE,
		removeFromInventory = LocalizationStrings.AGENT_GAME_PASS_REMOVE_FROM_INVENTORY,
	},
	subscription = {
		title = LocalizationStrings.AGENT_SUBSCRIPTION_TITLE,
		create = LocalizationStrings.AGENT_SUBSCRIPTION_CREATE,
		update = LocalizationStrings.AGENT_SUBSCRIPTION_UPDATE,
		activate = LocalizationStrings.AGENT_SUBSCRIPTION_ACTIVATE,
		deactivate = LocalizationStrings.AGENT_SUBSCRIPTION_DEACTIVATE,
		deactivateCancelRenewals = LocalizationStrings.AGENT_SUBSCRIPTION_DEACTIVATE_CANCEL_RENEWALS,
		delete = LocalizationStrings.AGENT_SUBSCRIPTION_DELETE,
	},
}

local byProductType = {
	consumable = LocalizationStrings.AGENT_SUBSCRIPTION_PRODUCT_TYPE_CONSUMABLE,
	currency = LocalizationStrings.AGENT_SUBSCRIPTION_PRODUCT_TYPE_CURRENCY,
	durable = LocalizationStrings.AGENT_SUBSCRIPTION_PRODUCT_TYPE_DURABLE,
}

local function summaryKeys(data) -- 2 equivalent calls inferred from this helper
	return data.itemKind ~= nil and byItemKind[data.itemKind] or v
end

local function idActionKey(p, data) -- 1 equivalent call inferred from this helper
	if data.action == "create" or data.action == "update" or data.action == "title" then
		return nil
	end
	if data.action == "deactivate" and data.cancelRenewals == true and p.deactivateCancelRenewals ~= nil then
		return p.deactivateCancelRenewals
	end
	return p[data.action]
end

local function itemIdText(data) -- 2 equivalent calls inferred from this helper
	return data.itemId or tostring(data.productId)
end

local function formatSummary(object, p: string, p2) -- 3 equivalent calls inferred from this helper
	return object:Format(p, p2)
end

local function formatPrice(priceInRobux: number) -- 5 equivalent calls inferred from this helper
	return NumberLocalization.localize(tostring(priceInRobux), LocalizationService.RobloxLocaleId)
end

local function kindText(data, object)
	return formatSummary(object, LocalizationStrings.AGENT_SUBSCRIPTION_PRODUCT_TYPE, {
		PRODUCT_TYPE = formatSummary(object, summaryKeys(data).title, {}), -- inferred equivalent call
	})
end

local function createCardTitle(data, object, p: string, p2: string) -- 1 equivalent call inferred from this helper
	return formatSummary(object, LocalizationStrings.AGENT_MONETIZATION_CREATE_TITLE, {
		NAME = data.name or p,
		PRICE = if data.priceInRobux ~= nil then formatPrice(data.priceInRobux) else p2, -- inferred equivalent call
	})
end

local function appendSubscriptionProductType(list, data, object)
	if data.itemKind ~= "subscription" or data.productType == nil then
		return
	end
	local entry = byProductType[data.productType]
	if entry == nil then
		return
	end
	table.insert(
		list,
		formatSummary(object, LocalizationStrings.AGENT_SUBSCRIPTION_PRODUCT_TYPE, {
			PRODUCT_TYPE = formatSummary(object, entry, {}), -- inferred equivalent call
		})
	)
end

local function devProductSummaryText(data, object, p: string, p2: string)
	local action = data.action
	if action == "create" then
		local name = data.name or p
		local price = if data.priceInRobux ~= nil then formatPrice(data.priceInRobux) else p2 -- inferred equivalent call
		if FFlagBuildExperienceMonetizationNativeUI then
			local formattedSummary = formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_PRICE, { -- inferred equivalent call
				PRICE = price,
			})
			if FFlagBuildExperienceMonetizationCardFixes then
				return (`{formattedSummary}\n{kindText(data, object)}`)
			end
			return formattedSummary
		end

		local formattedSummaries = {
			formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_CREATE, { NAME = name, PRICE = price }),
		}
		if data.description ~= nil then
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_DESCRIPTION, {
					DESCRIPTION = data.description,
				})
			)
		end

		return table.concat(formattedSummaries, "\n")
	elseif action == "update" then
		local productId = tostring(data.productId)
		local formattedSummaries = {
			formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_UPDATE, { PRODUCT_ID = productId }),
		}
		if data.name ~= nil then
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_NAME, { NAME = data.name })
			)
		end

		if data.description ~= nil then
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_DESCRIPTION, {
					DESCRIPTION = data.description,
				})
			)
		end

		if data.priceInRobux ~= nil then
			local price = formatPrice(data.priceInRobux) -- inferred equivalent call
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_PRICE, { PRICE = price })
			)
		end

		return table.concat(formattedSummaries, "\n")
	elseif action == "activate" then
		local productId = tostring(data.productId)
		return formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_ACTIVATE, { PRODUCT_ID = productId })
	elseif action == "deactivate" then
		local productId = tostring(data.productId)
		return formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_DEACTIVATE, { PRODUCT_ID = productId })
	end
	return formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_MANAGE, {})
end

local function itemSummaryText(data, object, p: string, p2: string)
	local action = data.action
	local summaryKeys2 = summaryKeys(data) -- inferred equivalent call
	if action == "create" then
		local name = data.name or p
		local price = if data.priceInRobux ~= nil then formatPrice(data.priceInRobux) else p2 -- inferred equivalent call

		local list
		if FFlagBuildExperienceMonetizationNativeUI then
			list = { formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_PRICE, { PRICE = price }) }
		else
			list = { formatSummary(object, summaryKeys2.create, { NAME = name, PRICE = price }) }
		end
		if FFlagBuildExperienceMonetizationCardFixes and FFlagBuildExperienceMonetizationNativeUI then
			table.insert(list, kindText(data, object))
		end
		appendSubscriptionProductType(list, data, object)
		if FFlagBuildExperienceMonetizationNativeUI then
			return table.concat(list, "\n")
		end
		if data.description ~= nil then
			table.insert(
				list,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_DESCRIPTION, {
					DESCRIPTION = data.description,
				})
			)
		end

		return table.concat(list, "\n")
	elseif action == "update" then
		local formattedSummaries = {
			formatSummary(object, summaryKeys2.update, { PRODUCT_ID = itemIdText(data) }), -- inferred equivalent call
		}
		if data.name ~= nil then
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_NAME, { NAME = data.name })
			)
		end

		if data.description ~= nil then
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_DESCRIPTION, {
					DESCRIPTION = data.description,
				})
			)
		end

		if data.priceInRobux ~= nil then
			local price = formatPrice(data.priceInRobux) -- inferred equivalent call
			table.insert(
				formattedSummaries,
				formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_PRICE, { PRICE = price })
			)
		end

		return table.concat(formattedSummaries, "\n")
	end
	local idActionKey2 = idActionKey(summaryKeys2, data) -- inferred equivalent call
	if idActionKey2 ~= nil then
		return formatSummary(object, idActionKey2, { PRODUCT_ID = itemIdText(data) }) -- inferred equivalent call
	end
	return formatSummary(object, LocalizationStrings.AGENT_DEV_PRODUCT_MANAGE, {})
end

local function summaryText(data, object, p: string, p2: string) -- 1 equivalent call inferred from this helper
	if not FFlagCreatorAgentChatMonetizationToolHelpers and data.itemKind == nil then
		return devProductSummaryText(data, object, p, p2)
	end
	return itemSummaryText(data, object, p, p2)
end

local function usesCreateCardLayout(data) -- 1 equivalent call inferred from this helper
	return FFlagBuildExperienceMonetizationCardFixes
		and FFlagBuildExperienceMonetizationNativeUI
		and data.action == "create"
end

local function cardText(data, object, p: string, p2: string)
	if usesCreateCardLayout(data) then -- inferred equivalent call
		local cardTitle = createCardTitle(data, object, p, p2) -- inferred equivalent call
		if data.description ~= nil and data.description ~= "" then
			return (`{cardTitle}\n{data.description}`)
		end
		return cardTitle
	end
	local summaryText2 = summaryText(data, object, p, p2) -- inferred equivalent call
	if FFlagBuildExperienceMonetizationNativeUI and data.action == "create" then
		return `{data.name or p}\n{summaryText2}`
	end
	return summaryText2
end

return {
	summaryKeys = summaryKeys,
	createCardTitle = createCardTitle,
	summaryText = summaryText,
	usesCreateCardLayout = usesCreateCardLayout,
	cardText = cardText,
}