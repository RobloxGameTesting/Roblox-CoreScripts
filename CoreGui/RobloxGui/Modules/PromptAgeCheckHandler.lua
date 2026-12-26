local Players = game:GetService("Players")
local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FStringLuaAppPlayButtonAgeCheckAmpFeatureName = SharedFlags.FStringLuaAppPlayButtonAgeCheckAmpFeatureName
local FStringLuaAppPlayButtonAgeCheckAmpNameSpace = SharedFlags.FStringLuaAppPlayButtonAgeCheckAmpNameSpace
local FFlagPioneerLeaveOnInExpFaeDownAge = SharedFlags.FFlagPioneerLeaveOnInExpFaeDownAge

local Logging = require(CorePackages.Workspace.Packages.AppCommonLib).Logging

local maybeLeavePioneerOnFaeDownAge = require(CorePackages.Workspace.Packages.PioneerUtils.maybeLeavePioneerOnFaeDownAge)

local PromptAgeCheckHandler = {}

local function onPromptAgeCheckRequested(player)
	local localPlayer = Players.LocalPlayer
	if player ~= localPlayer then
		return
	end

	local success, AmpUpsell = pcall(require, CorePackages.Workspace.Packages.AmpUpsell)
	if not success or not AmpUpsell or not AmpUpsell.InExpAmpWizardController then
		return
	end

	local success2, ApolloClient = pcall(require, CoreGui.RobloxGui.Modules.ApolloClient)
	if not success2 or not ApolloClient then
		return
	end

	AmpUpsell.InExpAmpWizardController.OpenAmpWizardContainerInExp(
		FStringLuaAppPlayButtonAgeCheckAmpFeatureName,
		function(kind, dict)
			local function notifyIfGranted() -- 1 equivalent call inferred from this helper
				if kind == "Granted" then
					local success, result = pcall(function()
						localPlayer:NotifyAgeCheckPassed()
					end)
					if not success then
						Logging.warn("PromptAgeCheckRequested: NotifyAgeCheckPassed failed: " .. tostring(result))
					end
				end
			end

			if FFlagPioneerLeaveOnInExpFaeDownAge then
				local ampEnums = AmpUpsell.AmpEnums
				local isSuccess = dict ~= nil
					and dict[ampEnums.ActionTypeEnum.AgeEstimation] == ampEnums.ActionStatusEnum.Success
				maybeLeavePioneerOnFaeDownAge(isSuccess, notifyIfGranted)
			else
				notifyIfGranted() -- inferred equivalent call
			end
		end,
		nil,
		"PromptAgeCheckRequested",
		nil,
		FStringLuaAppPlayButtonAgeCheckAmpNameSpace,
		ApolloClient
	)
end

function PromptAgeCheckHandler.init()
	Players.PromptAgeCheckRequested:Connect(onPromptAgeCheckRequested)
end

return PromptAgeCheckHandler