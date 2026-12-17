// !preview r2d3 data = structure(list(event_id = c(1, 1), concept_id = c(NA, 44191562), person_id = c(1, 1), start_date = c("2010-05-05", "2013-05-05"), end_date = c("2018-10-08", "2016-10-08"), type = c("observation_period","drug_exposure"), categories = 1:2), row.names = c(NA, -2L), class = "data.frame"),
/*console.log(JSON.stringify(data, null, 2));
console.table(data)*/

const margin = {
  right: 15,
  left: 15,
  top: 20,
  bottom: 20
};

const barHeight = 32
const handleRadius = 5
const minBarWidth = 1
const gap  = 12
const axisPad = 12
const labelPad = 8
const measurementMarkerWidth = barHeight
const pointEventTypes = new Set(["measurement", "observation"])

function isPointEvent(d) {
  return pointEventTypes.has(d.type);
}

function formatDate(value) {
  if (value === null || value === undefined || value === "") {
    return "NA";
  }

  return value;
}

function formatConceptId(value) {
  if (value === null || value === undefined || value === "") {
    return "NA";
  }

  return value;
}

function barLabel(d) {
  return `${d.type} | ${formatConceptId(d.concept_id)}`;
}

function tooltipText(d) {
  return [
    `Table: ${d.type}`,
    `Concept ID: ${formatConceptId(d.concept_id)}`,
    `Person ID: ${d.person_id}`,
    `Event ID: ${d.event_id}`,
    `Start: ${formatDate(d.start_date)}`,
    `End: ${formatDate(d.end_date)}`
  ].join("\n");
}

function labelX(scale, d) {
  if (isPointEvent(d)) {
    return scale(new Date(d.start_date)) - measurementMarkerWidth - labelPad;
  }

  return scale(new Date(d.start_date)) - labelPad;
}

function trianglePoints(scale, d, yScale) {
  const x = scale(new Date(d.start_date));
  const yTop = yScale(d.categories);
  const yBottom = yTop + barHeight;
  const xLeft = x - (measurementMarkerWidth / 2);
  const xRight = x + (measurementMarkerWidth / 2);

  return [
    `${x},${yTop}`,
    `${xLeft},${yBottom}`,
    `${xRight},${yBottom}`
  ].join(" ");
}

// Colour functions
// Colour functions
function startColor(d, i) {
  if (d.type == "observation_period") {
    return "#E1B12C";
  } else if (d.type == "drug_exposure") {
    return "#00B894";
  } else if (d.type == "condition_occurrence") {
    return "#D81B60";
  } else if (d.type == "measurement") {
    return "#E53935";
  } else if (d.type == "observation") {
    return "#8E44AD";
  } else if (d.type == "procedure_occurrence") {
    return "#1E88E5";
  }
  return "#999";
}

function dragColor(type) {
  if (type == "observation_period") {
    return "#FFD54F";
  } else if (type == "drug_exposure") {
    return "#55E6C1";
  } else if (type == "condition_occurrence") {
    return "#F06292";
  } else if (type == "measurement") {
    return "#FF6F60";
  } else if (type == "observation") {
    return "#B47CD9";
  } else if (type == "procedure_occurrence") {
    return "#64B5F6";
  }
  return "#999";
}

function endColor(type) {
  if (type == "observation_period") {
    return "#E1B12C";
  } else if (type == "drug_exposure") {
    return "#00B894";
  } else if (type == "condition_occurrence") {
    return "#D81B60";
  } else if (type == "measurement") {
    return "#E53935";
  } else if (type == "observation") {
    return "#8E44AD";
  } else if (type == "procedure_occurrence") {
    return "#1E88E5";
  }
  return "#999";
}

let currentTransform = d3.zoomIdentity;

var domainStart = new Date(1980, 0, 1);
    domainEnd = new Date(2026, 0, 1);

r2d3.onRender(function(data, svg, width, height, options) {
  const tooltipId = "patient-generator-timeline-tooltip";
  let tooltip = d3.select(`body #${tooltipId}`);

  if (tooltip.empty()) {
    tooltip = d3.select("body")
      .append("div")
      .attr("id", tooltipId)
      .style("position", "fixed")
      .style("z-index", "9999")
      .style("pointer-events", "none")
      .style("display", "none")
      .style("padding", "8px 10px")
      .style("border-radius", "6px")
      .style("background", "rgba(17, 17, 17, 0.92)")
      .style("color", "#fff")
      .style("font-family", "sans-serif")
      .style("font-size", "12px")
      .style("line-height", "1.4")
      .style("white-space", "pre-line")
      .style("box-shadow", "0 6px 18px rgba(0,0,0,0.22)");
  }

  function showTooltip(event, d) {
    tooltip
      .style("display", "block")
      .text(tooltipText(d));
    moveTooltip(event);
  }

  function showHoverLineAt(x) {
    const svgX = x + margin.left;

    hoverLine
      .style("display", "block")
      .raise()
      .attr("x1", svgX)
      .attr("x2", svgX);
  }

  function moveTooltip(event) {
    tooltip
      .style("left", `${event.clientX + 14}px`)
      .style("top", `${event.clientY + 14}px`);
  }

  function hideTooltip() {
    hoverLine.style("display", "none");
    tooltip.style("display", "none");
  }

  // Remove previous elements to prevent duplicates
  svg.selectAll("*").remove();

  const xScale = d3.scaleTime()
    .domain([domainStart, domainEnd])
    .range([0, width - margin.left - margin.right]);

  const yScale = d3.scaleBand()
      .domain(data.map(d => d.categories))
      .range([0, data.length * (barHeight + gap)])
      .paddingInner(gap / (barHeight + gap))
      .padding(0.2)

  const axisTop = d3.axisTop(xScale)
  const axisBottom = d3.axisBottom(xScale);
  const plotTop = margin.top;
  const plotBottom = height - margin.bottom;

  const hoverLine = svg
    .append("line")
    .attr("x1", 0)
    .attr("x2", 0)
    .attr("y1", plotTop)
    .attr("y2", plotBottom)
    .style("stroke", "rgba(17, 17, 17, 0.45)")
    .style("stroke-width", "1px")
    .style("stroke-dasharray", "4,4")
    .style("pointer-events", "none")
    .style("display", "none");

  var background = svg.attr("class", "hidden rectangle")
    .append("rect")
    .attr("class", "background")
    .attr("x", 0)
    .attr("y", margin.bottom)
    .attr("width", width)
    .attr("height", height - margin.bottom - margin.bottom)
    .style("fill", "white")

  var xAxisTop = svg
    .append("g")
    .attr("class", "axis_top")
    .attr("transform", (d,i)=>`translate(${margin.left} ${margin.top})`)
    .call(axisTop)

  var xAxisBottom = svg
    .append("g")
    .attr("class", "axis_bottom")
    .attr("transform", (d,i)=>`translate(${margin.left} ${height-margin.bottom})`)
    .call(axisBottom)

  // Keep the minimum width visual only. Both handles stay on their dates.
  function positionBars(scale, row = "") {
    const left = d => scale(new Date(d.start_date));
    const right = d => scale(new Date(d.end_date ?? d.start_date));
    const width = d => Math.max(minBarWidth, right(d) - left(d));
    const handleY = (d, offset) => yScale(d.categories) + barHeight / 2 +
      (width(d) < 2 * handleRadius ? offset : 0);

    g.selectAll("rect.rectGroup" + row)
      .attr("x", left)
      .attr("width", width);

    g.selectAll("circle.circleLeftGroup" + row)
      .attr("cx", left)
      .attr("cy", d => handleY(d, -handleRadius));

    g.selectAll("circle.circleRightGroup" + row)
      .attr("cx", right)
      .attr("cy", d => handleY(d, handleRadius));

    g.selectAll("text.barLabel" + row)
      .attr("x", d => labelX(scale, d));
  }

  function zooming(event) {
    currentTransform = event.transform;
    const xScaleUpdated = event.transform.rescaleX(xScale)

    xAxisTop
      .call(axisTop.scale(xScaleUpdated))

    xAxisBottom
      .call(axisBottom.scale(xScaleUpdated))

    positionBars(xScaleUpdated);
    g.selectAll("polygon.measurementMarker")
      .attr("points", d => trianglePoints(xScaleUpdated, d, yScale))
  }

  function dragStart(event, d) {
    hideTooltip();
    // console.log(event)
    bar = d3.select(this)
    bar.style("fill", dragColor(d.type))
    Shiny.setInputValue(
    "bar_start",
     d,
     {priority: "event"}
     );
  }

  // Standard move
  function dragMove(event, d) {
    if (!Number.isFinite(event.x) || d.start_date == null) return;
    const scale = d3.zoomTransform(svg.node()).rescaleX(xScale);
    const duration = new Date(d.end_date ?? d.start_date) - new Date(d.start_date);
    const start = d3.utcDay.round(scale.invert(event.x));
    const end = new Date(+start + duration);
    if (!Number.isFinite(+start) || !Number.isFinite(+end) || duration < 0) return;

    d.start_date = start;
    d.end_date = end;
    positionBars(scale, ".row_" + d.categories);
    hoverLine.style("display", "none");

    let name_start_date, name_end_date;

    if (d.type == "condition_occurrence") {
      // Branch A: Special naming for conditions
      // We make sure to assign to the same variable names used later
      name_start_date = "#condition_occurrence-condition_start_date input";
      name_end_date = "#condition_occurrence-condition_end_date input";
      
    } else if (d.type == "procedure_occurrence") {
      
      name_start_date = "#procedure_occurrence-procedure_date input";
      name_end_date = "#procedure_occurrence-procedure_end_date input";
    
    } else if (d.type == "measurement") {
            
      name_start_date = "#measurement-measurement_date input";

    } else {
        // Branch B: Standard naming pattern
        name_start_date = "#" + d.type + "-" + d.type + "_start_date input";
        name_end_date = "#" + d.type + "-" + d.type + "_end_date input";
    }

    // 3. Format the dates
    const value_start_date = d3.utcFormat("%Y-%m-%d")(new Date(d.start_date));
    const value_end_date = d3.utcFormat("%Y-%m-%d")(new Date(d.end_date));

    // 4. Update the DOM
    d3.select(name_start_date)
      .property("value", value_start_date)
      .dispatch("change");

    d3.select(name_end_date)
      .property("value", value_end_date)
      .dispatch("change");

    Shiny.setInputValue(
      "bar_move",
       d,
       {priority: "event"}
       );
  }

  function dragMeasurement(event, d) {
    let marker = d3.select(this)

    const zoom_state = d3.zoomTransform(svg.node());
    const xScaleUpdated = zoom_state.rescaleX(xScale);

    const row = d3.select(this).attr("class").split(/\s+/).filter(s=>s.startsWith("row_"))[0];
    const widget = document.querySelector('.html-widget');
    const root = widget.shadowRoot;

    d.start_date = xScaleUpdated.invert(event.x)
    marker.attr("points", trianglePoints(xScaleUpdated, d, yScale))

    const value_start_date = d3.timeFormat("%Y-%m-%d")(new Date(d.start_date));

    const name_start_date = d.type === "observation"
      ? "#observation-observation_date input"
      : "#measurement-measurement_date input";

    d3.select(name_start_date)
      .property("value", value_start_date)
      .dispatch("change");

    d3.select(root).select(".barLabel." + row)
      .attr("x", labelX(xScaleUpdated, d))
      .text(barLabel(d));

    Shiny.setInputValue(
      "bar_move",
      d,
      {priority: "event"}
    );
  }

  function resizeBar(event, d, side) {
    if (!Number.isFinite(event.x) || d.start_date == null) return false;

    const scale = d3.zoomTransform(svg.node()).rescaleX(xScale);
    const candidate = d3.utcDay.round(scale.invert(event.x));
    const start = new Date(d.start_date);
    const end = new Date(d.end_date ?? d.start_date);
    if (![candidate, start, end].every(date => Number.isFinite(+date))) return false;

    // Clamp against the opposite date, even if the pointer jumps across the bar.
    const date = side === "start"
      ? new Date(Math.min(+candidate, +end))
      : new Date(Math.max(+candidate, +start));
    d[side + "_date"] = date;
    positionBars(scale, ".row_" + d.categories);
    showHoverLineAt(scale(date));
    return true;
  }

  function dragRight(event, d) {
    if (!resizeBar(event, d, "end")) return;

    let name_end_date;

    if (d.type == "condition_occurrence") {
        name_end_date = "#condition_occurrence-condition_end_date input";
    } else if (d.type == "procedure_occurrence") {
        name_end_date = "#procedure_occurrence-procedure_end_date input";
    } else {
        name_end_date = "#" + d.type + "-" + d.type + "_end_date input";
    }

    const value_end_date = d3.utcFormat("%Y-%m-%d")(new Date(d.end_date));

    d3.select(name_end_date)
      .property("value", value_end_date)
      .dispatch("change");

    Shiny.setInputValue(
      "bar_move",
       d,
       {priority: "event"}
       );
  }

  function dragLeft(event, d) {
    if (!resizeBar(event, d, "start")) return;

    let name_start_date;
    if (d.type == "condition_occurrence") {
      name_start_date = "#condition_occurrence-condition_start_date input";
    } else if (d.type == "procedure_occurrence") {
      name_start_date = "#procedure_occurrence-procedure_date input";
    } else {
      name_start_date = "#" + d.type + "-" + d.type + "_start_date input";
    }
    const value_start_date = d3.utcFormat("%Y-%m-%d")(new Date(d.start_date));

    d3.select(name_start_date)
      .property("value", value_start_date)
      .dispatch("change");

    Shiny.setInputValue(
      "bar_move",
       d,
       {priority: "event"}
       );
  }

  function dragEnd(event, d) {
    hoverLine.style("display", "none");
    bar = d3.select(this)
    bar.style("fill", endColor(d.type))
    Shiny.setInputValue(
      "bar_end",
      d,
      {priority: "event"}
      );
  }

  const moveBar = d3.drag()
    .subject(function(event, d) {

      // Update from zoom event
      const zoom_state = d3.zoomTransform(svg.node());
      // Create new scale
      const xScaleUpdated = zoom_state.rescaleX(xScale);

      return {
        x: xScaleUpdated(new Date(d.start_date)),
      };
    })
    .on("start", dragStart)
    .on("drag", dragMove)
    .on("end", dragEnd)

  const elongLeft = d3.drag()
    .subject(function(event, d) {
      // Update from zoom event
      const zoom_state = d3.zoomTransform(svg.node());
      // Create new scale
      const xScaleUpdated = zoom_state.rescaleX(xScale);

      return {
        x: xScaleUpdated(new Date(d.start_date)),
      };
    })
    .on("start", dragStart)
    .on("drag", dragLeft)
    .on("end", dragEnd)

  const elongRight = d3.drag()
    .subject(function(event, d) {
      // Update from zoom event
      const zoom_state = d3.zoomTransform(svg.node());
      // Create new scale
      const xScaleUpdated = zoom_state.rescaleX(xScale);

      return {
        x: xScaleUpdated(new Date(d.end_date ?? d.start_date)),
      };
    })
    .on("start", dragStart)
    .on("drag", dragRight)
    .on("end", dragEnd)

  const moveMeasurement = d3.drag()
    .subject(function(event, d) {
      const zoom_state = d3.zoomTransform(svg.node());
      const xScaleUpdated = zoom_state.rescaleX(xScale);

      return {
        x: xScaleUpdated(new Date(d.start_date)),
      };
    })
    .on("start", dragStart)
    .on("drag", dragMeasurement)
    .on("end", dragEnd)

  let g = svg.append("g")

  g.selectAll("rect.rectGroup")
    .data(data.filter(d => !isPointEvent(d)))
    .enter()
    .append("rect")
    .attr("class", d => `rectGroup row_${d.categories}`)
    .attr("y", d => yScale(d.categories))
    .attr("height", barHeight)
    .style("fill", startColor)
    .style("cursor", "pointer")
    .call(moveBar)
    .on("mouseenter", showTooltip)
    .on("mousemove", moveTooltip)
    .on("mouseleave", hideTooltip)
    .attr("transform", `translate(${margin.left},${margin.top + axisPad})`)

  g.selectAll("polygon.measurementMarker")
    .data(data.filter(d => isPointEvent(d)))
    .enter()
    .append("polygon")
    .attr("class", d => `measurementMarker row_${d.categories}`)
    .attr("points", d => trianglePoints(xScale, d, yScale))
    .style("fill", startColor)
    .style("cursor", "move")
    .call(moveMeasurement)
    .on("mouseenter", showTooltip)
    .on("mousemove", moveTooltip)
    .on("mouseleave", hideTooltip)
    .attr("transform", `translate(${margin.left},${margin.top + axisPad})`)

  g.selectAll("text.barLabel")
    .data(data)
    .enter()
    .append("text")
    .attr("class", d => `barLabel row_${d.categories}`)
    .attr("x", d => labelX(xScale, d))
    .attr("y", d => yScale(d.categories) + (barHeight / 2))
    .attr("dy", "0.35em")
    .style("text-anchor", "end")
    .style("font-size", "13px")
    .style("font-family", "sans-serif")
    .style("font-weight", "400")
    .style("fill", "#111")
    .style("paint-order", "stroke")
    .style("stroke", "rgba(255,255,255,0.9)")
    .style("stroke-width", "3px")
    .style("pointer-events", "none")
    .text(d => barLabel(d))
    .attr("transform", `translate(${margin.left},${margin.top + axisPad})`)

  g.selectAll("circle.circleRightGroup")
    .data(data.filter(d => !isPointEvent(d)))
    .enter()
    .append("circle")
    .attr("class", d => `circleRightGroup row_${d.categories}`)
    .attr("r", handleRadius)
    .style("fill", startColor)
    .style("cursor", "ew-resize")
    .call(elongRight)
    .attr("transform", `translate(${margin.left},${margin.top + axisPad})`)

  g.selectAll("circle.circleLeftGroup")
    .data(data.filter(d => !isPointEvent(d)))
    .enter()
    .append("circle")
    .attr("class", d => `circleLeftGroup row_${d.categories}`)
    .attr("r", handleRadius)
    .style("fill", startColor)
    .style("cursor", "ew-resize")
    .call(elongLeft)
    .attr("transform", `translate(${margin.left},${margin.top + axisPad})`)

  const oneDay = 24 * 60 * 60 * 1000;
  const totalMilliseconds = domainEnd - domainStart;
  const maxZoom = totalMilliseconds / oneDay;


 var zoom = d3.zoom()
    .scaleExtent([1, maxZoom])
    .translateExtent([[0, 0], [width, height]])
    .on("zoom", zooming)

  svg
    .call(zoom)
    
  // The initial zoom event also positions bars and handles.
  svg
  .call(
    zoom.transform,
    currentTransform
    );


});
