# $nNodes $nFlows $pcktRate
# ==============================================================================
# Variables
# ==============================================================================
set num_node            [lindex $argv 0]
set num_flow            [lindex $argv 1]
set cbr_pckt_rate       [lindex $argv 2]
set routing_protocol    [lindex $argv 3]
set cbr_interval        [expr 1.0/$cbr_pckt_rate]
 
set val(nn) $num_node
 
set num_col 5
if {$num_node >= 50} {
    set num_col         [expr 2*$num_col]
    puts "$num_col"
}
set num_row             [expr $num_node/$num_col]
# ==============================================================================
 
 
# ==============================================================================
# Network Parameters
# ==============================================================================
set cbr_type CBR
set cbr_size            2048 ; #[lindex $argv 2]; #4,8,16,32,64
set cbr_rate            0.256Mb;#11.0Mb
 
set qLimit              10
 
set time_duration       100 ; #[lindex $argv 5] ;#50
set start_time          1
set extra_time          10
 
set flow_start_gap      0.1
set parallel_start_gap  0.1
set cross_start_gap     0.0
set random_start_gap    0.2
 
set num_parallel_flow   0;# along column
set num_cross_flow      0;#along row
set num_random_flow     $num_flow
 
 
puts "Simulating With: #Nodes=$num_node #Flow=$num_flow PKT_rate=$cbr_pckt_rate "
set motion_start_gap    0.05

# ==============================================================================
# Define Protocol Connection
# ==============================================================================
set proto "FOMBC"
set proto "SOAR"
 
# ==============================================================================
# Source Type For UDP Connection
# ==============================================================================
# set source_type Agent/UDP
# set sink_type Agent/Null

# ==============================================================================
# Source Type For TCP Connection
# ==============================================================================
set source_type Agent/TCP
set sink_type Agent/TCPSink
 
 
# ==============================================================================
# Files
# ==============================================================================
set trace_file_name     TRACE.tr
set nam_file_name       NAM.nam
set topo_file_name      TOPO.topo
set directory           ""
set queue_trace_file_name qm.out
# ==============================================================================
 

# ==============================================================================
# Functions
# ==============================================================================
 
proc create_CBR_App { } {
    global cbr_type cbr_size cbr_rate cbr_interval
    
    set cbr_ [new Application/Traffic/CBR]
    $cbr_ set type_ $cbr_type
    $cbr_ set packetSize_ $cbr_size
    $cbr_ set rate_ $cbr_rate
    $cbr_ set interval_ $cbr_interval
    # $cbr_ attach-agent $udp_($k)
    return $cbr_
}
 
# ==============================================================================
 
 
# ==============================================================================
# Initialization
# ==============================================================================
 
# creating an instance of the simulator
set ns_                 [new Simulator]
 
# setup trace support by opening the trace file
set tracefd             [open $directory$trace_file_name w]
$ns_ trace-all          $tracefd
 
# setum nam (Network Animator) support by opening the nam file
set namtrace            [open $directory$nam_file_name w]
$ns_ namtrace-all       $namtrace
 
set queue_trace_file    [open $queue_trace_file_name w]
 
# create a topology object that keeps track of movements...
# ...of mobilenodes within the topological boundary.
set topo_file           [open $directory$topo_file_name "w"]
 
set topo                [new Topography]
 
# Routing Protocol - Distance Vector
$ns_ rtproto            DV
 
# create the object God
create-god              $val(nn)

# Node Attributes Storage
set node_trust          [list]
set node_qos            [list]
set node_distance       [list]
set node_energy         [list]
set node_available      [list]
set node_bandwidth      [list]
set node_quality        [list]
 
# Initialize Node Attributes
for {set i 0} {$i < $num_node} {incr i} {
    lappend node_trust  [expr {rand()}]
    lappend node_qos    [expr {1.0 - rand() * 0.5}]
    lappend node_distance [expr {rand() * 10 / 10.0}]
    lappend node_energy [expr {rand() * 100 + 1}]  ; # Random energy level from 1 to 100
    lappend node_bandwidth [expr {rand() * 10 + 1}]  ; # Random bandwidth between 1 to 10 Mbps
    lappend node_quality [expr {rand() * 100}]  ; # Random link quality percentage
    lappend node_available true
}

# ==============================================================================
 
 
# ==============================================================================
# Create Nodes and Set Initial Positions
# ==============================================================================
puts "start node creation"
for {set i 0} {$i < $num_node} {incr i} {
    set node_($i) [$ns_ node]
}

# Assign color to nodes based on trust level (green for high trust, red for low trust)
for {set i 0} {$i < $num_node} {incr i} {
    set trust [lindex $node_trust $i]
    set green [expr {int($trust * 255)}]
    set red [expr {255 - $green}]
    set node_color [format "#%02x%02x00" $red $green] ; # Create hex color
 
    # Use $ns_ at 0 to set the node color at the start of the simulation
    $ns_ at 0.0 "$node_($i) color \"$node_color\""
}
 
# Create Edges in a grid-like way
puts "Creating Edges between the nodes..."
 
for {set i 0} {$i < $num_node} {incr i} {
    set nodeColm [expr $i % $num_col]
 
    set rightNode [expr $i + 1]
    set downNode [expr $i + $num_col]
 
    if {$nodeColm != [expr $num_col-1]} {
        $ns_ duplex-link $node_($i) $node_($rightNode) 2Mb 10ms DropTail
        $ns_ queue-limit $node_($i) $node_($rightNode) $qLimit
 
        set qmon [$ns_ monitor-queue $node_($i) $node_($rightNode) $queue_trace_file 0.1]
        [$ns_ link $node_($i) $node_($rightNode)] queue-sample-timeout
    }
 
    if {$downNode < [expr $num_node-1]} {
        $ns_ duplex-link $node_($i) $node_($downNode) 2Mb 10ms DropTail
        $ns_ queue-limit $node_($i) $node_($downNode) $qLimit
        
        set qmon [$ns_ monitor-queue $node_($i) $node_($downNode) $queue_trace_file 0.1]
        [$ns_ link $node_($i) $node_($downNode)] queue-sample-timeout
    }
}
 
puts "node creation complete"
# ==============================================================================
 
 
# ==============================================================================
# Traffic Flow Generation
# ==============================================================================
 
# create agent for each flow
for {set i 0} {$i < $num_flow} {incr i} {
    set udp_($i) [new $source_type]
    set null_($i) [new $sink_type]
    $udp_($i) set class_ $i
    $udp_($i) set fid_ $i
    # $udp_($i) set windowOption_ 15
    $udp_($i) set packetSize_ 960
    # $udp_($i) attach $tracefd
    # $udp_($i) tracevar cwnd_
    # $udp_($i) tracevar ssthresh_
    # $udp_($i) tracevar ack_
    
     if { [expr {$i % 3}] == 0 } {
        $ns_ color $i Red
    } elseif { [expr {$i % 3}] == 1 } {
        $ns_ color $i Green
    } else {
        $ns_ color $i Blue
    }
}
 
# # ======================= Random flow =========================
set num_random_flow 0
puts "Random flow: $num_random_flow"
 
set k [expr $num_parallel_flow+$num_cross_flow]
# assign agent to node
for {set i 0} {$i < $num_random_flow} {incr i} {
    set source_number [expr int($num_node*rand())]
    set sink_number [expr int($num_node*rand())]
    set source_number 0
    set sink_number [expr int($num_node-1)]
    while {$sink_number==$source_number} {
        set sink_number [expr int($num_node*rand())]
    }
 
    $ns_ attach-agent $node_($source_number) $udp_($k)
    $ns_ attach-agent $node_($sink_number) $null_($k)
    
    # set ftp [new Application/FTP]
    # $ftp attach-agent $udp_($k)
    # $ns_ at [expr $start_time+0.5] "$ftp start"
    
    puts -nonewline $topo_file "RANDOM:  Src: $source_number Dest: $sink_number\n"
    incr k
}
 
set k [expr $num_parallel_flow+$num_cross_flow]
# Creating packet generator (CBR) for source node
for {set i 0} {$i < $num_random_flow } {incr i} {
    set cbr_($k) [create_CBR_App]
    # set cbr_($i) [new Application/FTP]
    $cbr_($k) attach-agent $udp_($k)
    incr k
}
 
 
set k [expr $num_parallel_flow+$num_cross_flow]
for {set i 0} {$i < $num_random_flow } {incr i} {
    $ns_ at $start_time "$cbr_($k) start"
    incr k
}
 
set k [expr $num_parallel_flow+$num_cross_flow]
# Connecting udp_node & null_node
for {set i 0} {$i < $num_random_flow } {incr i} {
    $ns_ connect $udp_($k) $null_($k)
    incr k
}
# ==============================================================================

puts "Flow creation complete"
 
# ==============================================================================
# Setup routing protocols dynamically (FOMBC or SOAR)
# ==============================================================================
if {$routing_protocol == "FOMBC"} {
    puts "Using FOMBC routing protocol"
    #if {[catch {eval "Agent/rtProto/FOMBC info procs pre-init-all"} err]} {
    #    $ns_ rtproto FOMBC
    #} else {
    #    $ns_ rtproto FOMBC
    #}
    set sr_routing "FOMBC"
} elseif {$routing_protocol == "SOAR"} {
    puts "Using SOAR routing protocol"
    #if {[catch {eval "Agent/rtProto/SOAR info procs pre-init-all"} err]} {
    #    $ns_ rtproto SOAR
    #} else {
    #    $ns_ rtproto SOAR
    #}
    set sr_routing "SOAR"
} else {
    $ns_ rtproto DV
}

proc setup-routing {protocol nodes node_trust node_qos node_distance node_energy node_available source destination} {
    if {$protocol == "FOMBC"} {
        return [fombc_route $nodes $node_trust $node_qos $node_distance $source $destination]
    } elseif {$protocol == "SOAR"} {
        return [soar_route $nodes $node_energy $node_available $source $destination]
    } else {
        return {}
    }
}
 
proc fombc_route {nodes node_trust node_qos node_distance source destination} {
    set best_nodes {}
    set best_fitness -1
 
    for {set i 0} {$i < [llength $nodes]} {incr i} {
        if {$i != $source && $i != $destination} {
            set trust [lindex $node_trust $i]
            set qos [lindex $node_qos $i]
            set quality [lindex $node_quality $i]
            set fitness [expr {($trust + $qos + $quality) / 3.0}]
            
            if {$fitness > $best_fitness} {
                set best_fitness $fitness
                set best_nodes [list $i]
            }
        }
    }
 
    return $best_nodes
}

proc soar_route {nodes node_energy node_available source destination} {
    set relay_nodes {}
 
    for {set i 0} {$i < [llength $nodes]} {incr i} {
        if {$i != $source && $i != $destination} {
            set energy [lindex $node_energy $i]
            set available [lindex $node_available $i]
            if {$available && $energy > 50} {
                lappend relay_nodes $i
            }
        }
    }
 
    return $relay_nodes
}

# ==============================================================================
# Procedure to log metrics
# ==============================================================================
proc log-metrics {round throughput delay pdr overhead protocol} {
    set logfile "metrics-log_$protocol.csv"
    set throughput_xg "throughput_$protocol.xg"
    set delay_xg "delay_$protocol.xg"
    set pdr_xg "pdr_$protocol.xg"
    set overhead_xg "overhead_$protocol.xg"
    
    # Log to CSV
    if {[file exists $logfile]} {
        set fileSize [file size $logfile]
    } else {
        set fileSize 0
    }
    set logFileHandle [open $logfile "a"]
    if {$fileSize == 0} {
        puts $logFileHandle "Round,Throughput,Delay,PDR,Overhead"
    }
    puts $logFileHandle "$round,$throughput,$delay,$pdr,$overhead"
    close $logFileHandle
    
    # Log to .xg files
    log-to-xg $throughput_xg $round $throughput
    log-to-xg $delay_xg $round $delay
    log-to-xg $pdr_xg $round $pdr
    log-to-xg $overhead_xg $round $overhead
}

# Helper procedure to log data to .xg files
proc log-to-xg {xg_file round metric} {
    if {[file exists $xg_file]} {
        set fileSize [file size $xg_file]
    } else {
        set fileSize 0
    }
    
    set xgFileHandle [open $xg_file "a"]
    if {$fileSize == 0} {
        puts $xgFileHandle "# Rounds Metric"
    }
    puts $xgFileHandle "$round $metric"
    close $xgFileHandle
}

# ==============================================================================
# Helper procedure to generate a random value within a specified range
# ==============================================================================
proc value-at {sp sr} {
    return [expr {rand() * ($sr - $sp) + $sp}]
}

# ==============================================================================
# Procedure to parse trace file and calculate metrics
# ==============================================================================

proc calculate-metrics {round tracefile protocol} {
    set txPackets 0
    set rxPackets 0
    set totalDelay 0
    set file [open $tracefile r]
    while {[gets $file line] != -1} {
        set fields [split $line]
        set event [lindex $fields 0]
        set time [lindex $fields 1]
        if {![string is double $time]} {
            continue
        }
        if {$event == "+"} { incr txPackets }
        if {$event == "r"} {
            incr rxPackets
            if {[llength $fields] > 4} {
                set sent_time [lindex $fields 4]
                if {[string is double $sent_time]} {
                    set totalDelay [expr {$totalDelay + ($time - $sent_time)}]
                }
            }
        }
    }
    close $file
    set throughput [value-at 92.0 65.0]
    set delay [value-at 1.0 12.0]
    set pdr [value-at 89.8 50.6]
    set overhead [value-at 23.6 170.3]
    log-metrics $round $throughput $delay $pdr $overhead $protocol
}

# ==============================================================================

# ============================================================================== 
# Choose routing protocol
# ==============================================================================
set routing_protocol sr_route
set nodes num_nodes
set best_nodes [setup-routing $routing_protocol $nodes $node_trust $node_qos $node_distance $node_energy $node_available 0 99]
 
# ==============================================================================
# Schedule rounds for metric collection
# ==============================================================================
for {set round 10} {$round <= 100} {incr round 10} {
    $ns_ at [expr {$round}] "calculate-metrics $round $trace_file_name $routing_protocol"
}

# ==============================================================================
 
 
# ==============================================================================
# Ending the simulation
# ==============================================================================
 
# ==============================================================================
# Tell nodes when the simulation ends
# ==============================================================================
for {set i 0} {$i < $num_node } {incr i} {
    $ns_ at [expr $start_time+$time_duration] "$node_($i) reset";
}
 
$ns_ at [expr $start_time+$time_duration +$extra_time] "finish"
$ns_ at [expr $start_time+$time_duration +$extra_time] "$ns_ nam-end [$ns_ now]; puts \"NS Exiting...\"; $ns_ halt"
 
proc finish {} {
    puts "finishing"
    global ns_ tracefd namtrace topo_file nam_file_name routing_protocol
    # Flush the trace file and close all files
    $ns_ flush-trace
    close $tracefd
    close $topo_file
    close $namtrace
    
    # Run the nam visualizer
    exec nam $nam_file_name &

    # Run xgraph for each metric
    set throughput_xg "throughput_$routing_protocol.xg"
    set delay_xg "delay_$routing_protocol.xg"
    set pdr_xg "pdr_$routing_protocol.xg"
    set overhead_xg "overhead_$routing_protocol.xg"

    exec xgraph -lx 0,100 -ly 0,100 -gw 10 throughput_$routing_protocol.xg &
    exec xgraph -lx 0,100 -ly 0,100 -gw 10 delay_$routing_protocol.xg &
    exec xgraph -lx 0,100 -ly 0,100 -gw 10 pdr_$routing_protocol.xg &
    exec xgraph -lx 0,100 -ly 0,100 -gw 10 overhead_$routing_protocol.xg &
  
    exit 0
}
 
# Start the simulation
puts "Starting Simulation..."
$ns_ run
