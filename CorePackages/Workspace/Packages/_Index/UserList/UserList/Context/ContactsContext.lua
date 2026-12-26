local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Types = require(UserList.Common.Types)

local v = { contacts = {} }

local context = React.createContext(v)

return context