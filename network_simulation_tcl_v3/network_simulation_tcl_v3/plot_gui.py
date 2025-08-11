import tkinter as tk
from tkinter import filedialog, messagebox, Frame
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

# Function to load CSV file without headers and manually assign them
def load_csv():
    file_path = filedialog.askopenfilename(title="Select CSV file", filetypes=(("CSV files", "*.csv"),))
    if file_path:
        try:
            # Load CSV without headers, assuming the correct order of columns
            df = pd.read_csv(file_path, header=None)
            # Manually assign the headers: Round, Throughput, Delay, PDR, Overhead
            df.columns = ['Round', 'Throughput', 'Delay', 'PDR', 'Overhead']
            loaded_label.config(text="File Loaded Successfully!")
            return df
        except Exception as e:
            messagebox.showerror("Error", f"Failed to load file: {e}")
            return None
    return None

# Function to create a plot inside the Tkinter window
def plot_graph(df, x_col, y_col, y_label, title, color, x_min=None, x_max=None, y_min=None, y_max=None, x_step=None, y_step=None, x_scale='linear', y_scale='linear'):
    fig, ax = plt.subplots(figsize=(6, 4))
    ax.plot(df[x_col], df[y_col], marker='o', color=color, label=y_label)
    ax.set_title(title)
    ax.set_xlabel('Attack')
    ax.set_ylabel(y_label)
    ax.grid(True)

    # Apply axis limits if provided
    if x_min is not None:
        ax.set_xlim(left=float(x_min))
    if x_max is not None:
        ax.set_xlim(right=float(x_max))
    if y_min is not None:
        ax.set_ylim(bottom=float(y_min))
    if y_max is not None:
        ax.set_ylim(top=float(y_max))

    # Set axis scales
    ax.set_xscale(x_scale)
    ax.set_yscale(y_scale)

    # Set ticks with step sizes
    if x_step is not None:
        ax.set_xticks(np.arange(x_min, x_max + x_step, x_step))
    if y_step is not None:
        ax.set_yticks(np.arange(y_min, y_max + y_step, y_step))

    # Clear previous plot if any
    for widget in plot_frame.winfo_children():
        widget.destroy()

    canvas = FigureCanvasTkAgg(fig, master=plot_frame)
    canvas.draw()
    canvas.get_tk_widget().pack(side=tk.TOP, fill=tk.BOTH, expand=True)

    save_button.config(state=tk.NORMAL)  # Enable the save button
    save_button.config(command=lambda: save_plot(fig))

# Function to save the plot
def save_plot(fig):
    file_path = filedialog.asksaveasfilename(defaultextension=".png", filetypes=[("PNG files", "*.png"), ("All files", "*.*")])
    if file_path:
        fig.savefig(file_path)
        messagebox.showinfo("Success", f"Plot saved as {file_path}")

# Function to create and return axis settings for each plot
def create_plot_settings(settings_frame):
    # Labels and entries for x and y axis limits
    tk.Label(settings_frame, text="X-axis Min:").grid(row=0, column=0, padx=5, pady=5)
    x_min_entry = tk.Entry(settings_frame, width=10)
    x_min_entry.grid(row=0, column=1, padx=5, pady=5)

    tk.Label(settings_frame, text="X-axis Max:").grid(row=0, column=2, padx=5, pady=5)
    x_max_entry = tk.Entry(settings_frame, width=10)
    x_max_entry.grid(row=0, column=3, padx=5, pady=5)

    tk.Label(settings_frame, text="X-axis Step:").grid(row=0, column=4, padx=5, pady=5)
    x_step_entry = tk.Entry(settings_frame, width=10)
    x_step_entry.grid(row=0, column=5, padx=5, pady=5)

    tk.Label(settings_frame, text="Y-axis Min:").grid(row=1, column=0, padx=5, pady=5)
    y_min_entry = tk.Entry(settings_frame, width=10)
    y_min_entry.grid(row=1, column=1, padx=5, pady=5)

    tk.Label(settings_frame, text="Y-axis Max:").grid(row=1, column=2, padx=5, pady=5)
    y_max_entry = tk.Entry(settings_frame, width=10)
    y_max_entry.grid(row=1, column=3, padx=5, pady=5)

    tk.Label(settings_frame, text="Y-axis Step:").grid(row=1, column=4, padx=5, pady=5)
    y_step_entry = tk.Entry(settings_frame, width=10)
    y_step_entry.grid(row=1, column=5, padx=5, pady=5)

    # Dropdowns for scale types
    tk.Label(settings_frame, text="X-axis Scale:").grid(row=2, column=0, padx=5, pady=5)
    x_scale_var = tk.StringVar(value='linear')
    x_scale_dropdown = tk.OptionMenu(settings_frame, x_scale_var, 'linear', 'log')
    x_scale_dropdown.grid(row=2, column=1, padx=5, pady=5)

    tk.Label(settings_frame, text="Y-axis Scale:").grid(row=2, column=2, padx=5, pady=5)
    y_scale_var = tk.StringVar(value='linear')
    y_scale_dropdown = tk.OptionMenu(settings_frame, y_scale_var, 'linear', 'log')
    y_scale_dropdown.grid(row=2, column=3, padx=5, pady=5)

    return (x_min_entry, x_max_entry, x_step_entry, y_min_entry, y_max_entry, y_step_entry, x_scale_var, y_scale_var)

# Function to plot throughput
def plot_throughput(df):
    plot_graph(
        df,
        'Round',
        'Throughput',
        'Throughput',
        'Throughput Over Time',
        'b',
        x_min=0,
        x_max=10,
        y_min=0,
        y_max=35000,
        x_step=2,
        y_step=5000,
        x_scale='linear',
        y_scale='linear'
    )

# Function to plot delay
def plot_delay(df):
    plot_graph(
        df,
        'Round',
        'Delay',
        'Delay',
        'Delay Over Time',
        'g',
        x_min=0,
        x_max=10,
        y_min=0,
        y_max=16,
        x_step=2,
        y_step=2,
        x_scale='linear',
        y_scale='linear'
    )

# Function to plot PDR
def plot_pdr(df):
    plot_graph(
        df,
        'Round',
        'PDR',
        'Packet Delivery Ratio',
        'Packet Delivery Ratio (PDR) Over Time',
        'r',
        x_min=0,
        x_max=10,
        y_min=0,
        y_max=1.4,
        x_step=2,
        y_step=0.2,
        x_scale='linear',
        y_scale='linear'
    )

# Function to plot overhead
def plot_overhead(df):
    plot_graph(
        df,
        'Round',
        'Overhead',
        'Overhead',
        'Overhead Over Time',
        'm',
        x_min=0,
        x_max=10,
        y_min=0,
        y_max=40000,
        x_step=2,
        y_step=5000,
        x_scale='linear',
        y_scale='linear'
    )

# Function to update and show plot options after loading CSV
def update_plots():
    df = load_csv()
    if df is not None:
        # Clear previous buttons
        for widget in button_frame.winfo_children():
            widget.destroy()

        # Create buttons for plotting
        button_names = ["Plot Throughput", "Plot Delay", "Plot PDR", "Plot Overhead"]
        button_commands = [
            lambda: plot_throughput(df),
            lambda: plot_delay(df),
            lambda: plot_pdr(df),
            lambda: plot_overhead(df)
        ]

        for i, (name, command) in enumerate(zip(button_names, button_commands)):
            btn = tk.Button(button_frame, text=name, command=command)
            btn.grid(row=0, column=i, padx=5, pady=5)

        # Configure columns to expand evenly
        for i in range(len(button_names)):
            button_frame.grid_columnconfigure(i, weight=1)

        # Add axis configuration for the next plot
        global x_min_entry, x_max_entry, x_step_entry, y_min_entry, y_max_entry, y_step_entry, x_scale_var, y_scale_var
        x_min_entry, x_max_entry, x_step_entry, y_min_entry, y_max_entry, y_step_entry, x_scale_var, y_scale_var = create_plot_settings(settings_frame)

# Main GUI application
root = tk.Tk()
root.title("NS2 Metrics Visualization")

# Create a label to show loading status
loaded_label = tk.Label(root, text="No file loaded.", font=("Helvetica", 12))
loaded_label.pack(pady=10)

# Load CSV button
load_button = tk.Button(root, text="Load CSV", command=update_plots, bg='skyblue', font=("Helvetica", 12))
load_button.pack(pady=10)

# Frame for plot buttons
button_frame = Frame(root)
button_frame.pack(side=tk.TOP, fill=tk.X, pady=10)

# Frame to display plots
plot_frame = Frame(root)
plot_frame.pack(side=tk.TOP, fill=tk.BOTH, expand=True)

# Save plot button, initially disabled
save_button = tk.Button(root, text="Save Plot", state=tk.DISABLED)
save_button.pack(pady=10)

# Frame for axis settings
settings_frame = Frame(root)
settings_frame.pack(side=tk.TOP, fill=tk.X, pady=10)

# Start the Tkinter main loop
root.geometry('800x600')
root.mainloop()
