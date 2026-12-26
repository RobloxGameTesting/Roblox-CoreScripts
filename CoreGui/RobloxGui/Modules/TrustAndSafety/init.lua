local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")

local Roact = require(CorePackages.Packages.Roact)
local Rodux = require(CorePackages.Packages.Rodux)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)

local Dependencies = require(script.Dependencies)
local Localization = Dependencies.Localization
local LocalizationProvider = require(Dependencies.LocalizationProvider)
local playerInterface = require(Dependencies.playerInterface)

local Constants = require(script.Resources.Constants)
local GlobalConfig = require(script.GlobalConfig)
local Reducers = require(script.Reducers)
local TrustAndSafetyApp = require(script.Components.TrustAndSafetyApp)
local TrustAndSafetyAppPolicy = require(script.TrustAndSafetyAppPolicy)

local OpenReportDialog = require(script.Actions.OpenReportDialog)
local OpenReportMenu = require(script.Actions.OpenReportMenu)
local BeginReportFlow = require(script.Actions.BeginReportFlow)
local SetVoiceReportingFlow = require(script.Actions.SetVoiceReportingFlow)
local SessionUtility = require(script.Utility.SessionUtility)

local FetchPlaceInfo = require(script.Thunks.FetchPlaceInfo)

local class = {}

function class:getInstance()
	if not self._initialized then
		self:initialize()
		self._initialized = true
	end
	return self
end

function class:initialize()
	if GlobalConfig.propValidation then
		Roact.setGlobalConfig({ propValidation = true })
	end

	if GlobalConfig.elementTracing then
		Roact.setGlobalConfig({ elementTracing = true })
	end

	self.store = self:createStore()
	self.store:dispatch(FetchPlaceInfo(game.GameId))

	self.localization = self:createLocalization()

	self.root = Roact.createElement(RoactRodux.StoreProvider, { store = self.store }, {
		PolicyProvider = Roact.createElement(TrustAndSafetyAppPolicy.Provider, {
			policy = { TrustAndSafetyAppPolicy.Mapper },
		}, {
			LocalizationProvider = Roact.createElement(LocalizationProvider, {
				localization = self.localization,
			}, {
				TrustAndSafety = Roact.createElement(TrustAndSafetyApp),
			}),
		}),
	})

	self.element = Roact.mount(self.root, CoreGui, "TrustAndSafety")
end

function class:createStore()
	local Reducers2 = Reducers
	local loggerMiddlewares = { Rodux.thunkMiddleware }
	if GlobalConfig.logStore then
		table.insert(loggerMiddlewares, Rodux.loggerMiddleware)
	end
	return Rodux.Store.new(Reducers2, nil, loggerMiddlewares)
end

function class:createLocalization()
	local robloxLocaleId = LocalizationService.RobloxLocaleId
	local localization = Localization.new(robloxLocaleId)

	LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(function()
		local robloxLocaleId = LocalizationService.RobloxLocaleId
		localization:SetLocale(robloxLocaleId)
	end)

	return localization
end

function class:openReportDialog(p, p2)
	self.store:dispatch(SetVoiceReportingFlow(true))
	self.store:dispatch(BeginReportFlow(p, p2))
end

function class:openReportMenu()
	self.store:dispatch(SetVoiceReportingFlow(true))
	self.store:dispatch(BeginReportFlow())
end

local TrustAndSafety = {}

function TrustAndSafety.openReportDialogForPlayer(player, p)
	assert(playerInterface(player) and t.instanceIsA("Player")(player))
	SessionUtility.startAbuseReportSession(p)
	class:getInstance():openReportDialog(Constants.ReportType.Player, player)
end
function TrustAndSafety.openReportDialogForPlace(p)
	SessionUtility.startAbuseReportSession(p)
	class:getInstance():openReportDialog(Constants.ReportType.Place)
end
function TrustAndSafety.openReportMenu(self)
	SessionUtility.startAbuseReportSession(self)
	class:getInstance():openReportMenu()
end

return TrustAndSafety