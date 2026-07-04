using Sockets

# Define listening and forwarding addresses
listen_port = 4321
forward_ip = "192.168.229.128"
forward_port = 4321

# Establish a single connection to the forwarding address
forward_socket = connect(forward_ip, forward_port)

function handle_client(client::TCPSocket)
    try
        @async while isopen(client) && isopen(forward_socket)
            data = readavailable(client)
            if !isempty(data)
                write(forward_socket, data)
                flush(forward_socket)
            end
        end
    catch e
        println("Error: ", e)
    finally
        #close(client)
    end
end

function start_server()
    server = listen(IPv4(0), listen_port)
    println("Listening on port ", listen_port)
    while true
        client = accept(server)
        @async handle_client(client)
    end
end

start_server()
