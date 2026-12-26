local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t

local PageNavigationWatcher = Roact.PureComponent:extend("PageNavigationWatcher")
PageNavigationWatcher.validateProps = t.strictInterface({
	desiredPage = t.string,
	onNavigateTo = t.optional(t.callback),
	onNavigateAway = t.optional(t.callback),

	currentPage = t.string,
	menuOpen = t.boolean,
})

function PageNavigationWatcher:init(p)
	self:setState({
		lastPage = p.currentPage,
		lastMenuOpen = p.menuOpen,
	})
end

function PageNavigationWatcher:render()
	return Roact.createFragment(self.props[Roact.Children])
end

function PageNavigationWatcher:didUpdate()
	local lastPage = self.state.lastPage
	local lastMenuOpen = self.state.lastMenuOpen
	local currentPage = self.props.currentPage
	local menuOpen = self.props.menuOpen

	if lastPage ~= currentPage or lastMenuOpen ~= menuOpen then
		self:setState({
			lastPage = currentPage,
			lastMenuOpen = menuOpen,
		})

		if currentPage == self.props.desiredPage and menuOpen and self.props.onNavigateTo ~= nil then
			self.props.onNavigateTo()
		elseif
			lastPage == self.props.desiredPage and lastMenuOpen and self.props.onNavigateAway ~= nil
			or lastMenuOpen and not menuOpen and self.props.onNavigateAway ~= nil
		then
			self.props.onNavigateAway()
		end
	end
end

return RoactRodux.UNSTABLE_connect2(function(p)
	return {
		currentPage = p.menuPage,
		menuOpen = p.isMenuOpen,
	}
end)(PageNavigationWatcher)