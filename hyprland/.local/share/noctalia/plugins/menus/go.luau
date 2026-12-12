--!nonstrict
-- A prefix of the launcher that goes straight to one list of the lists panel:
-- opening the panel closes the launcher, and what is typed next narrows the list.
return function(list)
  local function onQuery(query)
    launcher.setResults(query, {})
    noctalia.runAsync({ "noctalia", "msg", "panel-open", "dots/menus:lists", list })
  end
  return onQuery, function() end
end
