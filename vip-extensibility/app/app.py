# Dummy sales app for the VIP example. All of the data is made up.

from pathlib import Path

import pandas as pd
from shiny import reactive
from shiny.express import input, render, ui

sales = pd.read_csv(Path(__file__).parent / "sales.csv")

ui.page_opts(title="Dummy sales app", fillable=False)

with ui.sidebar():
    ui.input_select("region", "Region", ["All", *sorted(sales["region"].unique())])

    @render.download(label="Download report", filename="sales-report.csv")
    def report():
        yield filtered().to_csv(index=False)


@reactive.calc
def filtered():
    if input.region() == "All":
        return sales
    return sales[sales["region"] == input.region()]


ui.div("Example only. All numbers are made up.", class_="alert alert-warning py-2")

with ui.value_box():
    "Total revenue"

    @render.text
    def total():
        return f"${filtered()['revenue'].sum():,.0f}"


with ui.card():
    ui.card_header("Sales by month")

    @render.data_frame
    def table():
        return render.DataGrid(filtered(), width="100%")
