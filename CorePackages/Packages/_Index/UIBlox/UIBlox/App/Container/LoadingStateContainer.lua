local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local t = require(parent4.t)

local RetrievalStatus = require(parent3.App.Loading.Enum.RetrievalStatus)
local LoadingStatePage = require(parent3.App.Container.LoadingStatePage)
local FailedStatePage = require(parent3.App.Container.FailedStatePage)

local LoadingStateContainer = Roact.PureComponent:extend("LoadingStateContainer")

LoadingStateContainer.validateProps = t.strictInterface({
	dataStatus = RetrievalStatus.isEnumValue,

	renderOnLoaded = t.callback,

	renderOnFailed = t.optional(t.callback),

	onRetry = t.optional(t.callback),

	renderOnLoading = t.optional(t.callback),

	renderOnEmpty = t.optional(t.callback),
})

function LoadingStateContainer:init()
	self.statePages = {
		[RetrievalStatus.NotStarted] = function()
			if self.props.renderOnEmpty then
				return self.props.renderOnEmpty()
			end
			if self.props.renderOnLoading then
				return self.props.renderOnLoading()
			end
			return Roact.createElement(LoadingStatePage)
		end,

		[RetrievalStatus.Fetching] = function()
			if self.props.renderOnLoading then
				return self.props.renderOnLoading()
			end
			return Roact.createElement(LoadingStatePage)
		end,

		[RetrievalStatus.Failed] = function()
			if self.props.renderOnFailed then
				return self.props.renderOnFailed()
			end
			return Roact.createElement(FailedStatePage, { onRetry = self.props.onRetry })
		end,

		[RetrievalStatus.Done] = function()
			return self.props.renderOnLoaded()
		end,
	}
end

function LoadingStateContainer:render()
	return self.statePages[self.props.dataStatus]()
end

return LoadingStateContainer