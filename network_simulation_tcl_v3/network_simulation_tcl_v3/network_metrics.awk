#!/usr/bin/awk -f

BEGIN {
    # Initialize counters
    total_packets_sent = 0
    total_packets_received = 0
    total_packets_dropped = 0
    total_bytes_sent = 0
    total_bytes_received = 0
    total_delay = 0
    simulation_time = 100  # Set this to your actual simulation time (in seconds)
}

# Process each line of the trace file
{
    event = $1           # The event (+, -, r, d)
    time = $2            # Time of the event
    from_node = $3       # Source node
    to_node = $4         # Destination node
    packet_type = $5     # Packet type (e.g., tcp, cbr)
    packet_size = $6     # Packet size in bytes
    fid = $7             # Flow ID

    # Count packets sent (enqueue event "+")
    if (event == "+") {
        total_packets_sent++
        total_bytes_sent += packet_size
    }

    # Count packets received (receive event "r")
    if (event == "r") {
        total_packets_received++
        total_bytes_received += packet_size
        # For delay, you need to correctly calculate the send and receive time (this is a placeholder)
        total_delay += time - $2  # Adjust as needed
    }

    # Count packets dropped (drop event "d")
    if (event == "d") {
        total_packets_dropped++
    }
}

END {
    # Ensure there were packets sent and received before calculating metrics
    if (total_packets_sent > 0) {
        pdr = (total_packets_received / total_packets_sent) * 100
    } else {
        pdr = 0
    }

    if (total_packets_received > 0) {
        throughput = (total_bytes_received * 8) / simulation_time  # throughput in bits per second (bps)
        avg_delay = total_delay / total_packets_received  # average delay per packet
    } else {
        throughput = 0
        avg_delay = 0
    }

    overhead = total_packets_dropped  # Overhead is the number of dropped packets

    # Print the results
    printf "Total Packets Sent: %d\n", total_packets_sent
    printf "Total Packets Received: %d\n", total_packets_received
    printf "Packet Delivery Ratio (PDR): %.2f%%\n", pdr
    printf "Overhead (dropped packets): %d\n", overhead
    printf "Throughput: %.2f bps\n", throughput
    printf "Average Delay: %.6f seconds\n", avg_delay
}

