python

```
import os
import re
import math
import tkinter as tk
from tkinter import ttk

class SolarSystemSlideshow:
    def __init__(self, root):
        self.root = root
        self.root.title("Lexomasticon - Solar System Kinetic Engine")
        self.root.geometry("680x620")
        self.root.configure(bg="#0b0c10")
        
        self.planets = ["Mercury", "Venus", "Earth", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune"]
        self.metrics = [
            "Light Travel Time", "Orbit Duration", "Surface Temperature", 
            "Radius & Circumference", "Speed of Rotation", "Axial Tilt Angle", 
            "Moons", "Distance to Earth", "Gravitational Pull", "Discovery", "Flybys", "Factoid"
        ]
        
        # Scaling rotation speeds (positive = forward, negative = retrograde)
        self.rotation_speeds = {
            "Mercury": 0.5, "Venus": -0.1, "Earth": 5.0, "Mars": 4.8,
            "Jupiter": 12.0, "Saturn": 11.0, "Uranus": -7.0, "Neptune": 10.0
        }
        
        # Real planet axial tilts converted into radians for spatial matrix tracking
        self.axial_tilts = {
            "Mercury": math.radians(0.03),
            "Venus": math.radians(177.3),
            "Earth": math.radians(23.4),
            "Mars": math.radians(25.2),
            "Jupiter": math.radians(3.1),
            "Saturn": math.radians(26.7),
            "Uranus": math.radians(97.8),   
            "Neptune": math.radians(28.3)   
        }
        
        self.angles = {p: 0.0 for p in self.planets}
        self.current_planet_idx = 0
        self.current_metric_idx = 0
        
        self.data_matrix = {}
        self.load_dynamic_matrix()
        
        # UI Canvas
        self.canvas = tk.Canvas(root, width=680, height=140, bg="#0b0c10", highlightthickness=0)
        self.canvas.pack(pady=10)

        self.display_frame = tk.Frame(root, bg="#1f2833", bd=2, relief="groove")
        self.display_frame.pack(pady=15, padx=30, fill="both", expand=True)
        
        self.lbl_planet = tk.Label(self.display_frame, text="", fg="#66fcf1", bg="#1f2833", font=("Arial", 22, "bold"))
        self.lbl_planet.pack(pady=10)
        
        self.lbl_metric = tk.Label(self.display_frame, text="", fg="#45a29e", bg="#1f2833", font=("Arial", 12, "uppercase", "bold"))
        self.lbl_metric.pack(pady=2)
        
        self.lbl_value = tk.Label(self.display_frame, text="", fg="#ffffff", bg="#1f2833", font=("Arial", 14), wrap=550, justify="center")
        self.lbl_value.pack(pady=25, padx=20, fill="both", expand=True)

        self.control_panel = tk.Frame(root, bg="#0b0c10")
        self.control_panel.pack(pady=15)
        
        btn_prev_p = tk.Button(self.control_panel, text="◁ Planet", command=self.prev_planet, bg="#45a29e", fg="#0b0c10", font=("Arial", 10, "bold"), width=10)
        btn_prev_p.grid(row=0, column=0, padx=5)
        
        btn_prev_m = tk.Button(self.control_panel, text="⌥ Prev Fact", command=self.prev_metric, bg="#1f2833", fg="#66fcf1", font=("Arial", 10), width=10)
        btn_prev_m.grid(row=0, column=1, padx=5)

        btn_next_m = tk.Button(self.control_panel, text="⌘ Next Fact", command=self.next_metric, bg="#1f2833", fg="#66fcf1", font=("Arial", 10), width=10)
        btn_next_m.grid(row=0, column=2, padx=5)
        
        btn_next_p = tk.Button(self.control_panel, text="Planet ▷", command=self.next_planet, bg="#45a29e", fg="#0b0c10", font=("Arial", 10, "bold"), width=10)
        btn_next_p.grid(row=0, column=3, padx=5)
        
        self.lbl_value.bind("<Button-1>", lambda e: self.next_metric())
        self.display_frame.bind("<Button-1>", lambda e: self.next_metric())

        self.update_slideshow_view()
        self.animate_rotation()

    def animate_rotation(self):
        self.canvas.delete("all")
        
        # Central Sun node
        self.canvas.create_oval(5, 40, 35, 80, fill="#ffcc00", outline="#ff6600", width=2)
        self.canvas.create_line(35, 60, 660, 60, fill="#222629", width=1, dash=(2, 4))
        self.canvas.create_text(340, 15, text="LEXOMASTICON AXIAL TILT KINETIC ENGINE", fill="#45a29e", font=("Arial", 8, "bold"))
        
        p_colors = ["#aaaaaa", "#e3bb76", "#2b82c9", "#e05a47", "#d4a373", "#e2bf7d", "#4b9cd3", "#3a6073"]
        p_sizes = [8, 12, 13, 10, 20, 17, 15, 14]
        
        for i, p in enumerate(self.planets):
            cx = 75 + (i * 75)
            cy = 60
            r = p_sizes[i]
            tilt = self.axial_tilts[p]
            
            self.angles[p] += self.rotation_speeds[p] * 0.05
            
            if i == self.current_planet_idx:
                self.canvas.create_oval(cx-(r+6), cy-(r+6), cx+(r+6), cy+(r+6), outline="#66fcf1", width=1, dash=(2, 2))
            
            # Base Sphere
            self.canvas.create_oval(cx-r, cy-r, cx+r, cy+r, fill=p_colors[i], outline="#ffffff", width=1)
            
            # Axial Tilt Pole Line
            axis_len = r + 4
            x1 = cx - axis_len * math.sin(tilt)
            y1 = cy - axis_len * math.cos(tilt)
            x2 = cx + axis_len * math.sin(tilt)
            y2 = cy + axis_len * math.cos(tilt)
            self.canvas.create_line(x1, y1, x2, y2, fill="#e05a47" if i == self.current_planet_idx else "#555555", width=1.5)
            
            # Tilted Rotational Surface Tracker
            raw_x = (r - 3) * math.cos(self.angles[p])
            raw_y = (r - 5) * math.sin(self.angles[p]) * 0.4
            
            tilted_x = cx + (raw_x * math.cos(tilt) - raw_y * math.sin(tilt))
            tilted_y = cy + (raw_x * math.sin(tilt) + raw_y * math.cos(tilt))
            
            self.canvas.create_oval(tilted_x-2, tilted_y-2, tilted_x+2, tilted_y+2, fill="#ffffff", outline="#111111")
            
            if p == "Saturn":
                rx1 = cx - (r+14) * math.cos(tilt)
                ry1 = cy - (r+14) * math.sin(tilt)
                rx2 = cx + (r+14) * math.cos(tilt)
                ry2 = cy + (r+14) * math.sin(tilt)
                self.canvas.create_line(rx1, ry1, rx2, ry2, fill="#ddba82", width=3)
                
            self.canvas.create_text(cx, 110, text=p, fill="#ffffff" if i == self.current_planet_idx else "#888888", font=("Arial", 9, "bold" if i == self.current_planet_idx else "normal"))

        self.root.after(30, self.animate_rotation)

    def load_dynamic_matrix(self):
        md_file = "solar-system-appendix.md"
        if os.path.exists(md_file):
            with open(md_file, "r", encoding="utf-8") as f:
                content = f.read()
            blocks = content.split("### ")
            for block in blocks[1:]:
                lines = block.strip().split("\n")
                if not lines: continue
                planet_name = lines.strip()
                self.data_matrix[planet_name] = {}
                for line in lines[1:]:
                    if line.startswith("- **"):
                        match = re.match(r"-\s*\*\*(.*?)\*\*:\s*(.*)", line)
                        if match:
                            m_name, m_val = match.group(1), match.group(2)
                            self.data_matrix[planet_name][m_name] = m_val
        
        if not self.data_matrix:
            fallback_times = ["3.2 min", "6.0 min", "8.3 min", "12.7 min", "43.2 min", "79.3 min", "159.6 min", "249.9 min"]
            fallback_tilts = ["0.034°", "177.3°", "23.44°", "25.19°", "3.13°", "26.73°", "97.77°", "28.32°"]
            fallback_facts = [
                "Mercury lacks a thick atmosphere, trapping no heat despite closeness to Sun.",
                "Venus spins so backward and slowly that its day is longer than its entire orbital year.",
                "Earth is the only known planet in the celestial universe capable of harboring organic life.",
                "Mars is home to Olympus Mons, the tallest active volcano structure in the Solar System.",
                "Jupiter's total physical mass is more than twice all other planets combined.",
                "Saturn has a density lower than water and would float inside a massive ocean tank.",
                "Uranus rotates completely tilted on its side, rolling around its solar path over 84 years.",
                "Neptune experiences ultra-violent supersonic wind storms reaching speeds up to 2,100 km/h."
            ]
            for idx, p in enumerate(self.planets):
                self.data_matrix[p] = {
                    "Light Travel Time": fallback_times[idx],
                    "Axial Tilt Angle": fallback_tilts[idx],
                    "Orbit Duration": "See companion markdown appendix for core metrics.",
                    "Factoid": fallback_facts[idx]
                }

    def update_slideshow_view(self):
        planet = self.planets[self.current_planet_idx]
        metric = self.metrics[self.current_metric_idx]
        value = self.data_matrix.get(planet, {}).get(metric, "Data metric profile configured in companion markdown file.")
        
        self.lbl_planet.config(text=planet)
        self.lbl_metric.config(text=metric)
        self.lbl_value.config(text=value)

    def next_metric(self):
        self.current_metric_idx = (self.current_metric_idx + 1) % len(self.metrics)
        self.update_slideshow_view()

    def prev_metric(self):
        self.current_metric_idx = (self.current_metric_idx - 1) % len(self.metrics)
        self.update_slideshow_view()

    def next_planet(self):
        self.current_planet_idx = (self.current_planet_idx + 1) % len(self.planets)
        self.current_metric_idx = 0
        self.update_slideshow_view()

    def prev_planet(self):
        self.current_planet_idx = (self.current_planet_idx - 1) % len(self.planets)
        self.current_metric_idx = 0
        self.update_slideshow_view()

if __name__ == "__main__":
    root = tk.Tk()
    app = SolarSystemSlideshow(root)
    root.mainloop()
```
