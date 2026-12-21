-- Each painter supplies fabric, hair, skin, trousers, contrast fabric and trim.
return function(coat,hair,skin,legs,trim,metal)
  local out={{"k",0x181623},{"w",0xfff4db},{"v",0xffe6c5},{"j",0x452b3a},
    {"y",0xb05948},{"z",0x743c42},{"P",0xe5b584},{"Q",0x804b3b},{"V",0xf5d19a}}
  for _,pair in ipairs({{"abcdef",coat},{"ABCD",hair},{"qrstu",skin},{"ghil",legs},{"EFGH",trim},{"MN",metal}}) do
    local chars=pair[1]
    assert(#pair[2]==#chars,chars)
    for i,c in ipairs(pair[2]) do table.insert(out,{chars:sub(i,i),c}) end
  end
  return out
end
