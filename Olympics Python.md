python

```
import os
import re
import tkinter as tk
from tkinter import ttk

class LexomasticonEngine:
    def __init__(self, root):
        self.root = root
        self.root.title("Lexomasticon - O Corpus Engine")
        self.root.geometry("600x500")
        self.root.configure(bg="#1e1e1e")
        
        self.corpus_data = []
        self.load_dynamic_corpus()
        
        # UI Header Custom Vector Canvas
        self.canvas = tk.Canvas(root, width=600, height=80, bg="#1e1e1e", highlightthickness=0)
        self.canvas.pack(pady=10)
        self.draw_rings_graphic()
        
        # Search Entry Label
        lbl = tk.Label(root, text="Search O Corpus / Predictive Text Input:", fg="#ffffff", bg="#1e1e1e", font=("Arial", 11, "bold"))
        lbl.pack(anchor="w", x=40)
        
        # Input Box
        self.search_var = tk.StringVar()
        self.search_var.trace_add("write", self.on_keystroke)
        self.search_box = tk.Entry(root, textvariable=self.search_var, font=("Arial", 12), width=50, bg="#2d2d2d", fg="#ffffff", insertbackground="white")
        self.search_box.pack(pady=5)
        
        # Predictive Text Listbox
        self.suggestion_box = tk.Listbox(root, height=4, width=50, bg="#3d3d3d", fg="#a2e8dd", font=("Arial", 10), highlightthickness=0)
        self.suggestion_box.pack(pady=2)
        self.suggestion_box.bind("<<ListboxSelect>>", self.on_suggestion_select)
        
        # Output Results Window
        self.output_text = tk.Text(root, height=12, width=65, bg="#111111", fg="#cccccc", font=("Courier", 10), wrap="word")
        self.output_text.pack(pady=15)
        
        self.refresh_display(self.corpus_data)

    def draw_rings_graphic(self):
        # Decorative dynamic vector aesthetic confirmation path
        colors = ["#0081C8", "#EE334E", "#00A651", "#FFB612"]
        coords = [(180, 40), (240, 40), (300, 40), (360, 40)]
        for i, (x, y) in enumerate(coords):
            self.canvas.create_oval(x-20, y-20, x+20, y+20, outline=colors[i % len(colors)], width=3)
        self.canvas.create_text(270, 15, text="LEXOMASTICON INTEGRATION ACTIVE", fill="#ffffff", font=("Arial", 10, "tracking"))

    def load_dynamic_corpus(self):
        md_file = "O_corpus_appendix.md"
        if os.path.exists(md_file):
            with open(md_file, "r", encoding="utf-8") as f:
                content = f.read()
            blocks = content.split("### ")
            for block in blocks[1:]:
                lines = block.strip().split("\n")
                if not lines: continue
                year = lines[0].strip()
                keywords, data = [], ""
                for line in lines[1:]:
                    if line.startswith("- **Keywords**::") or line.startswith("- **Keywords**:"):
                        keywords = [k.strip().lower() for k in line.split(":", 1)[1].strip().split(",")]
                    elif line.startswith("- **Data**::") or line.startswith("- **Data**:"):
                        data = line.split(":", 1)[1].strip()
                self.corpus_data.append({"year": year, "keywords": keywords, "raw_data": data})
        else:
            # Safe structural fallback sequence if file missing
            self.corpus_data = [
                {"year": "-776", "keywords": ["first athletic games", "zeus", "olympia", "stadion foot race"], "raw_data": "First athletic games in honour of Zeus are held at Olympia with one event, the stadion foot race."},
                {"year": "-724", "keywords": ["diaulos foot-race", "two lengths", "olympic games"], "raw_data": "Diaulos foot-race (two lengths of the stadium) is added to the schedule of the Olympic Games."}
            ]

    def on_keystroke(self, *args):
        query = self.search_var.get().lower().strip()
        self.suggestion_box.delete(0, tk.END)
        if not query:
            self.refresh_display(self.corpus_data)
            return
        
        matches = []
        seen_suggestions = set()
        for item in self.corpus_data:
            for kw in item["keywords"]:
                if query in kw and kw not in seen_suggestions:
                    self.suggestion_box.insert(tk.END, kw)
                    seen_suggestions.add(kw)
            if query in item["year"] or query in item["raw_data"].lower():
                matches.append(item)
                
        self.refresh_display(matches)

    def on_suggestion_select(self, event):
        if not self.suggestion_box.curselection(): return
        selected_kw = self.suggestion_box.get(self.suggestion_box.curselection()[0])
        self.search_box.delete(0, tk.END)
        self.search_box.insert(0, selected_kw)
        
        matches = [item for item in self.corpus_data if any(selected_kw in kw for kw in item["keywords"])]
        self.refresh_display(matches)

    def refresh_display(self, data_list):
        self.output_text.delete("1.0", tk.END)
        if not data_list:
            self.output_text.insert(tk.END, "No database properties matched the predictive filter query.")
            return
        for item in data_list:
            display_block = f"Year: {item['year']}\nData: {item['raw_data']}\n{'-'*55}\n"
            self.output_text.insert(tk.END, display_block)

if __name__ == "__main__":
    root = tk.Tk()
    app = LexomasticonEngine(root)
    root.mainloop()
```