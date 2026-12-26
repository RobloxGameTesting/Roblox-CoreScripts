local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)

local Config = require(ExpChat.Config)
local FStringExpChatSummaryPrefixText = require(ExpChat.Flags.FStringExpChatSummaryPrefixText)
local FFlagExpChatPolishSummaryMessageUI = require(ExpChat.Flags.FFlagExpChatPolishSummaryMessageUI)

local function ceilToEven(x: number): number -- 1 equivalent call inferred from this helper
	local v = math.ceil(x)
	if v % 2 == 1 then
		v += 1
	end
	return math.max(0, v)
end

local function calculateSummaryTextSize(x: number): number -- 4 equivalent calls inferred from this helper
	return math.max(0, x - 2)
end

local function getSummaryTextSizeFromConfiguration() -- 2 equivalent calls inferred from this helper
	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if chatWindowConfiguration then
		return calculateSummaryTextSize(chatWindowConfiguration.TextSize) -- inferred equivalent call
	end
	return calculateSummaryTextSize(Config.ChatWindowTextSize) -- inferred equivalent call
end

local function getSummaryIconPrefix(p: number?): string
	if FFlagExpChatPolishSummaryMessageUI then
		local summaryTextSize
		if p then
			summaryTextSize = calculateSummaryTextSize(p) -- inferred equivalent call
		else
			summaryTextSize = getSummaryTextSizeFromConfiguration() -- inferred equivalent call
		end

		local result = ceilToEven(summaryTextSize * 3 / 4) -- inferred equivalent call
		return `<font weight='600' size="{result}" family='rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json'>{Foundation.Enums.IconName.Nebula}</font>{FStringExpChatSummaryPrefixText}`
	end
	return `<font weight='600' family='rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json'>{Foundation.Enums.IconName.Nebula}</font>{FStringExpChatSummaryPrefixText}`
end

local function wrapInSummaryMutedStyle(p: string, value: string?, p2: number?): string
	if FFlagExpChatPolishSummaryMessageUI then
		local hex = UIBlox.App.Style.Colors.LightGrey:ToHex()

		local summaryTextSize
		if p2 then
			summaryTextSize = calculateSummaryTextSize(p2) -- inferred equivalent call
		else
			summaryTextSize = getSummaryTextSizeFromConfiguration() -- inferred equivalent call
		end

		return `<font color='#{hex}' weight='600' size="{summaryTextSize}">{p}</font>`
	end

	local v = Config.ChatWindowTextSize - 2
	return `<font color='#{value or "BCBEC8"}' size="{v}">{p}</font>`
end

return {
	getSummaryIconPrefix = getSummaryIconPrefix,
	wrapInSummaryMutedStyle = wrapInSummaryMutedStyle,
}