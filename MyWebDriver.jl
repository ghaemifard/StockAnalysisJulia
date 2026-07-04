using WebDriver
using   Gumbo, Cascadia
using EzXML
 
capabilities = Capabilities("firefox")

# wd = RemoteWebDriver(capabilities, host = "127.0.0.1", port = 4444)
wd = RemoteWebDriver(capabilities, host = "127.0.0.1", port = 64193)
status(wd)


session = Session(wd)

current_url(session)

@time navigate!(session, "http://www.tsetmc.com/Loader.aspx?ParTree=15131F")

current_url(session )
 
@time begin 
    
    html = Gumbo.parsehtml( source(session))
    
    els = eachmatch(Selector("#main > div"), html.root)
    

    
    # @info " $(nodeText( divs[2])), $(nodeText( divs[10])), $(nodeText( divs[13])), $(nodeText( divs[23])), $(nodeText( divs[24]))"
     
end
 

bl = true
while bl 
    @async begin
        html = parsehtml( source(session))
        els = eachmatch(Selector(".t0c:nth-child(1)"), html.root)

        e = els[4]
        divs = eachmatch(Selector(" div"), e.parent)
        @info " $(nodeText( divs[2])), $(nodeText( divs[10])), $(nodeText( divs[13])), $(nodeText( divs[23])), $(nodeText( divs[24]))"
        
    end
    sleep(5)
end

bl = false

