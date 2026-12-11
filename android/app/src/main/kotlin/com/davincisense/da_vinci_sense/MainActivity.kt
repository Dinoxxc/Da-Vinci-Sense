package com.davincisense.da_vinci_sense

import android.content.ClipData
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.MediaStore
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    private val channelName = "com.davincisense/keepsake"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveImage" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName") ?: "da_vinci_sense_keepsake.png"
                        if (bytes == null) {
                            result.error("INVALID_ARGS", "Missing image bytes", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = savePngToMediaStore(bytes, fileName)
                            Log.d("Keepsake", "Saved to gallery: $uri")
                            result.success(uri?.toString())
                        } catch (e: Exception) {
                            Log.e("Keepsake", "saveImage failed", e)
                            result.error("SAVE_FAILED", e.message, null)
                        }
                    }

                    "shareImage" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName") ?: "da_vinci_sense_keepsake.png"
                        val text = call.argument<String>("text") ?: "Da Vinci Sense — Geometria Mentis"
                        if (bytes == null) {
                            result.error("INVALID_ARGS", "Missing image bytes", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = savePngToMediaStore(bytes, fileName)
                            if (uri == null) {
                                result.error("SHARE_FAILED", "Unable to create share URI", null)
                                return@setMethodCallHandler
                            }
                            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                                type = "image/png"
                                putExtra(Intent.EXTRA_STREAM, uri)
                                putExtra(Intent.EXTRA_TEXT, text)
                                clipData = ClipData.newRawUri("Da Vinci Sense", uri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            val chooser = Intent.createChooser(shareIntent, "Share Keepsake")
                            chooser.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            startActivity(chooser)
                            result.success(true)
                        } catch (e: Exception) {
                            Log.e("Keepsake", "shareImage failed", e)
                            result.error("SHARE_FAILED", e.message, null)
                        }
                    }

                    "exportPdf" -> {
                        val fileName = call.argument<String>("fileName") ?: "da_vinci_sense_grand_dossier.pdf"
                        val forShare = call.argument<Boolean>("forShare") ?: false
                        @Suppress("UNCHECKED_CAST")
                        val args = call.arguments as? Map<String, Any?> ?: emptyMap()
                        try {
                            val pdfBytes = renderGrandDossierPdf(args)
                            val uri = savePdfToDownloads(pdfBytes, fileName)
                            if (uri == null) {
                                result.error("PDF_FAILED", "Unable to save PDF", null)
                                return@setMethodCallHandler
                            }
                            if (forShare) {
                                val title = args["title"] as? String ?: "Geometria Mentis"
                                val shareIntent = Intent(Intent.ACTION_SEND).apply {
                                    type = "application/pdf"
                                    putExtra(Intent.EXTRA_STREAM, uri)
                                    putExtra(Intent.EXTRA_TEXT, "Da Vinci Sense — $title (Grand Dossier)")
                                    clipData = ClipData.newRawUri("Da Vinci Sense Dossier", uri)
                                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                }
                                val isIdShare = args["isIndonesian"] as? Boolean ?: false
                                val chooser = Intent.createChooser(
                                    shareIntent,
                                    if (isIdShare) "Bagikan Grand Dossier PDF" else "Share Grand Dossier PDF"
                                )
                                chooser.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                startActivity(chooser)
                            }
                            Log.d("Keepsake", "Exported 13-page PDF: $uri (share=$forShare)")
                            result.success(uri.toString())
                        } catch (e: Exception) {
                            Log.e("Keepsake", "exportPdf failed", e)
                            result.error("PDF_FAILED", e.message, null)
                        }
                    }

                    "vibrate" -> {
                        val pattern = call.argument<String>("pattern") ?: "tick"
                        val level = (call.argument<Int>("level") ?: 2).coerceIn(1, 3)
                        performHapticVibration(pattern, level)
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("UNCHECKED_CAST")
    private fun renderGrandDossierPdf(args: Map<String, Any?>): ByteArray {
        val title = args["title"] as? String ?: "The Architect"
        val orientation = args["orientation"] as? String ?: "Analytical"
        val epigraph = args["epigraph"] as? String ?: ""
        val cadenceTitle = args["cadenceTitle"] as? String ?: "Reflective Observer"
        val cadenceBody = args["cadenceBody"] as? String ?: ""
        val isId = args["isIndonesian"] as? Boolean ?: false
        val dateLabel = args["dateLabel"] as? String ?: "2026"
        val totalSolves = (args["totalSolves"] as? Number)?.toInt() ?: 0
        val completedCodices = (args["completedCodices"] as? Number)?.toInt() ?: 0
        val totalSeals = (args["totalSeals"] as? Number)?.toInt() ?: 0

        val rawRadii = args["radii"] as? List<Number> ?: List(8) { 0.7 }
        val radii = rawRadii.map { it.toFloat().coerceIn(0.30f, 0.96f) }
        val dimLabels = args["dimensionLabels"] as? List<String> ?: listOf(
            "Logic", "Memory", "Intuition", "Precision",
            "Creativity", "Perception", "Numerical", "Spatial"
        )
        val strengths = args["strengths"] as? List<Map<String, Any?>> ?: emptyList()
        val horizons = args["horizons"] as? List<Map<String, Any?>> ?: emptyList()
        val dimensions = args["dimensions"] as? List<Map<String, Any?>> ?: emptyList()

        val doc = PdfDocument()
        val totalPages = 5 + dimensions.size // 4 intro + 8 dimensions + 1 colophon = 13 pages

        val bgPaint = Paint().apply { color = Color.parseColor("#F7F4EC") }
        val goldStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#8B6C3A")
            style = Paint.Style.STROKE
            strokeWidth = 1.8f
        }
        val fineStroke = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#C6AD7E")
            style = Paint.Style.STROKE
            strokeWidth = 0.8f
        }
        val labelPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#8B6C3A")
            textSize = 10.5f
            letterSpacing = 0.20f
            typeface = Typeface.SERIF
        }
        val h1Paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#2B1F14")
            textSize = 30f
            typeface = Typeface.create(Typeface.SERIF, Typeface.BOLD)
        }
        val h2Paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#2B1F14")
            textSize = 20f
            typeface = Typeface.create(Typeface.SERIF, Typeface.BOLD)
        }
        val h3Paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#2B1F14")
            textSize = 15.5f
            typeface = Typeface.create(Typeface.SERIF, Typeface.BOLD)
        }
        val italicPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#4A3724")
            textSize = 14.5f
            typeface = Typeface.create(Typeface.SERIF, Typeface.ITALIC)
        }
        val bodyPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#2B1F14")
            textSize = 13.5f
            typeface = Typeface.SERIF
        }

        fun drawFrame(c: Canvas, pageNum: Int) {
            c.drawRect(0f, 0f, 595f, 842f, bgPaint)
            c.drawRect(26f, 26f, 569f, 816f, goldStroke)
            c.drawRect(34f, 34f, 561f, 808f, fineStroke)
            // Corner ornaments
            c.drawCircle(34f, 34f, 4f, goldStroke)
            c.drawCircle(561f, 34f, 4f, goldStroke)
            c.drawCircle(34f, 808f, 4f, goldStroke)
            c.drawCircle(561f, 808f, 4f, goldStroke)

            c.drawText("DA VINCI SENSE  ·  GEOMETRIA MENTIS", 58f, 64f, labelPaint)
            c.drawLine(58f, 74f, 537f, 74f, fineStroke)
            c.drawLine(58f, 774f, 537f, 774f, fineStroke)
            val footer = "VERSA MORPH  ·  $pageNum / $totalPages"
            c.drawText(footer, 58f, 794f, labelPaint)
        }

        var pageIdx = 1

        // ── PAGE 1: COVER PLATE ─────────────────────────────────────────────
        run {
            val page = doc.startPage(PdfDocument.PageInfo.Builder(595, 842, pageIdx).create())
            val c = page.canvas
            drawFrame(c, pageIdx)

            val centerText = Paint(labelPaint).apply { textAlign = Paint.Align.CENTER }
            val centerH1 = Paint(h1Paint).apply { textAlign = Paint.Align.CENTER; textSize = 36f }
            val centerItalic = Paint(italicPaint).apply { textAlign = Paint.Align.CENTER; textSize = 16f }

            c.drawText(if (isId) "MONOGRAF PRIBADI · GRAND DOSSIER" else "PERSONAL MONOGRAPH · GRAND DOSSIER", 297.5f, 148f, centerText)

            // Central Vitruvian emblem
            val cx = 297.5f
            val cy = 296f
            c.drawCircle(cx, cy, 84f, goldStroke)
            c.drawCircle(cx, cy, 62f, fineStroke)
            c.drawRect(cx - 58f, cy - 58f, cx + 58f, cy + 58f, fineStroke)
            drawRegularPolygon(c, cx, cy, 78f, 8, fineStroke)
            c.drawLine(cx - 94f, cy, cx + 94f, cy, fineStroke)
            c.drawLine(cx, cy - 94f, cx, cy + 94f, fineStroke)

            c.drawText(title, 297.5f, 444f, centerH1)
            c.drawText(
                if (isId) "Orientasi · $orientation" else "Orientation · $orientation",
                297.5f, 474f, centerText
            )
            c.drawLine(140f, 494f, 455f, 494f, fineStroke)

            drawWrappedText(c, epigraph, 96f, 534f, 403f, 24f, italicPaint)

            // Honor Seal (Magister Completus only when full 1,050 Chronicle is mastered)
            c.drawRect(160f, 624f, 435f, 672f, goldStroke)
            val isMasterComplete = totalSolves >= 1050
            c.drawText(
                if (isMasterComplete) "MAGISTER COMPLETUS" else "GEOMETRIA MENTIS · EDITION",
                297.5f, 646f, centerText
            )
            c.drawText(
                if (isMasterComplete) {
                    if (isId) "Chronicle Tuntas · $dateLabel" else "Chronicle Complete · $dateLabel"
                } else {
                    if (isId) "Diterbitkan ($totalSolves / 1.050) · $dateLabel" else "Issued ($totalSolves / 1,050) · $dateLabel"
                },
                297.5f, 663f, centerItalic.apply { textSize = 12.5f }
            )

            c.drawText("VERSA MORPH  ·  EDITION v1.3.0", 297.5f, 744f, centerText)
            doc.finishPage(page)
            pageIdx++
        }

        // ── PAGE 2: EXECUTIVE PORTRAIT & 8-DIMENSION CONSTELLATION ──────────
        run {
            val page = doc.startPage(PdfDocument.PageInfo.Builder(595, 842, pageIdx).create())
            val c = page.canvas
            drawFrame(c, pageIdx)

            c.drawText(if (isId) "BAGIAN I · PETA KONSTELASI PIKIRAN" else "PART I · CONSTELLATION MAP", 58f, 108f, labelPaint)
            c.drawText(
                if (isId) "Konstelasi 8 Dimensi Geometria Mentis" else "Eight-Dimension Mind Constellation",
                58f, 138f, h2Paint
            )

            // Vector 8-Dimension Octagon Radar (purely visual, zero numeric scores)
            drawConstellationOctagon(c, 297.5f, 336f, 132f, radii, dimLabels, goldStroke, fineStroke, labelPaint)

            c.drawLine(58f, 514f, 537f, 514f, fineStroke)
            c.drawText(if (isId) "RITME OBSERVASI" else "OBSERVATIONAL CADENCE", 58f, 542f, labelPaint)
            c.drawText(cadenceTitle, 58f, 568f, h3Paint)
            var y = drawWrappedText(c, cadenceBody, 58f, 592f, 479f, 20f, bodyPaint)
            y += 18f

            c.drawText(if (isId) "REKAM EKSPEDISI CHRONICLE" else "CHRONICLE EXPEDITION LEDGER", 58f, y, labelPaint)
            y += 22f
            val ledgerText = if (isId) {
                "Eksperimen Tuntas: $totalSolves / 1.050   ·   Codex Selesai: $completedCodices / 21   ·   Segel Diraih: $totalSeals / 25"
            } else {
                "Studies Completed: $totalSolves / 1,050   ·   Codices Mastered: $completedCodices / 21   ·   Seals Granted: $totalSeals / 25"
            }
            c.drawText(ledgerText, 58f, y, italicPaint)
            doc.finishPage(page)
            pageIdx++
        }

        // ── PAGE 3: NATURAL STRENGTHS (TOP 3) ───────────────────────────────
        run {
            val page = doc.startPage(PdfDocument.PageInfo.Builder(595, 842, pageIdx).create())
            val c = page.canvas
            drawFrame(c, pageIdx)

            c.drawText(if (isId) "BAGIAN II · KEKUATAN ALAMI" else "PART II · NATURAL STRENGTHS", 58f, 108f, labelPaint)
            c.drawText(
                if (isId) "Tiga Pilar Dominan Pikiran Anda" else "Your Three Dominant Pillars",
                58f, 138f, h2Paint
            )
            var y = 176f
            for ((idx, item) in strengths.withIndex()) {
                val sName = item["name"] as? String ?: ""
                val sSummary = item["summary"] as? String ?: ""
                val sReflection = item["reflection"] as? String ?: ""
                c.drawText("0${idx + 1}  ·  $sName", 58f, y, h3Paint)
                y += 22f
                y = drawWrappedText(c, sSummary, 58f, y, 479f, 20f, bodyPaint)
                y += 8f
                y = drawWrappedText(c, sReflection, 58f, y, 479f, 19f, italicPaint)
                y += 22f
                if (idx < strengths.size - 1) {
                    c.drawLine(58f, y - 10f, 537f, y - 10f, fineStroke)
                    y += 8f
                }
            }
            doc.finishPage(page)
            pageIdx++
        }

        // ── PAGE 4: HORIZONS OF GROWTH (BOTTOM 2) ───────────────────────────
        run {
            val page = doc.startPage(PdfDocument.PageInfo.Builder(595, 842, pageIdx).create())
            val c = page.canvas
            drawFrame(c, pageIdx)

            c.drawText(if (isId) "BAGIAN III · RUANG EKSPLORASI" else "PART III · HORIZONS OF GROWTH", 58f, 108f, labelPaint)
            c.drawText(
                if (isId) "Dimensi yang Siap Terus Diasah" else "Dimensions Ready for Further Inquiry",
                58f, 138f, h2Paint
            )
            var y = 178f
            val intro = if (isId) {
                "Dalam Geometria Mentis, tidak ada kelemahan yang menghakimi — setiap dimensi yang lebih tenang adalah ruang eksplorasi baru yang dapat memperluas ketajaman deduksi Anda."
            } else {
                "Within Geometria Mentis, there are no punitive flaws — every quieter dimension is an open horizon ready to widen the breadth of your deductive vision."
            }
            y = drawWrappedText(c, intro, 58f, y, 479f, 21f, italicPaint)
            y += 26f

            for ((idx, item) in horizons.withIndex()) {
                val hName = item["name"] as? String ?: ""
                val hGuidance = item["guidance"] as? String ?: ""
                val hTrial = item["trial"] as? String ?: ""
                c.drawText("${idx + 1}.  $hName", 58f, y, h3Paint)
                y += 24f
                y = drawWrappedText(c, hGuidance, 58f, y, 479f, 21f, bodyPaint)
                y += 12f
                c.drawText(
                    if (isId) "REKOMENDASI LATIHAN" else "RECOMMENDED PRACTICE",
                    58f, y, labelPaint
                )
                y += 18f
                y = drawWrappedText(c, hTrial, 58f, y, 479f, 20f, italicPaint)
                y += 30f
                if (idx < horizons.size - 1) {
                    c.drawLine(58f, y - 14f, 537f, y - 14f, fineStroke)
                    y += 12f
                }
            }
            doc.finishPage(page)
            pageIdx++
        }

        // ── PAGES 5..12: 8 INDIVIDUAL DIMENSION CHAPTERS ────────────────────
        for ((dIdx, dim) in dimensions.withIndex()) {
            val page = doc.startPage(PdfDocument.PageInfo.Builder(595, 842, pageIdx).create())
            val c = page.canvas
            drawFrame(c, pageIdx)

            val roman = dim["roman"] as? String ?: ""
            val dName = dim["name"] as? String ?: ""
            val dSubtitle = dim["subtitle"] as? String ?: ""
            val dResonance = dim["resonance"] as? String ?: ""
            val dAnalysis = dim["analysis"] as? String ?: ""
            val dReflection = dim["reflection"] as? String ?: ""
            val dPractice = dim["practice"] as? String ?: ""

            c.drawText(
                if (isId) "BAB DIMENSI $roman" else "DIMENSION CHAPTER $roman",
                58f, 108f, labelPaint
            )
            c.drawText(dName, 58f, 142f, h1Paint)
            c.drawText(dSubtitle, 58f, 168f, italicPaint)

            // Qualitative Resonance Badge (zero numbers)
            c.drawRect(58f, 184f, 286f, 214f, goldStroke)
            c.drawText(dResonance.uppercase(), 72f, 203f, labelPaint)

            // Unique geometric motif per dimension (sides = 3 + dIdx)
            val gx = 468f
            val gy = 166f
            c.drawCircle(gx, gy, 52f, fineStroke)
            drawRegularPolygon(c, gx, gy, 44f, 3 + (dIdx % 6), goldStroke)
            c.drawCircle(gx, gy, 16f, fineStroke)

            c.drawLine(58f, 240f, 537f, 240f, fineStroke)

            var y = 274f
            c.drawText(if (isId) "ANALISIS POLA BERPIKIR" else "DEDUCTIVE PROFILE", 58f, y, labelPaint)
            y += 22f
            y = drawWrappedText(c, dAnalysis, 58f, y, 479f, 22f, bodyPaint)
            y += 24f

            c.drawText(if (isId) "REFLEKSI DALAM EKSPERIMEN" else "EXPERIMENTAL REFLECTION", 58f, y, labelPaint)
            y += 22f
            y = drawWrappedText(c, dReflection, 58f, y, 479f, 22f, italicPaint)
            y += 24f

            c.drawText(if (isId) "ARAH PENDALAMAN" else "PATH OF MASTERY", 58f, y, labelPaint)
            y += 22f
            drawWrappedText(c, dPractice, 58f, y, 479f, 22f, bodyPaint)

            doc.finishPage(page)
            pageIdx++
        }

        // ── PAGE 13: 3-ACT CHRONICLE LEDGER & OFFICIAL COLOPHON ─────────────
        run {
            val page = doc.startPage(PdfDocument.PageInfo.Builder(595, 842, pageIdx).create())
            val c = page.canvas
            drawFrame(c, pageIdx)

            c.drawText(if (isId) "BAGIAN AKHIR · KOLOFON & MANUSKRIP" else "EPILOGUE · CHRONICLE & COLOPHON", 58f, 108f, labelPaint)
            c.drawText(
                if (isId) "Tiga Babak Perjalanan & Pengesahan" else "Three Acts of Inquiry & Colophon",
                58f, 138f, h2Paint
            )

            var y = 180f
            val acts = if (isId) {
                listOf(
                    "Babak I · Kebangkitan (Codex I – VII)" to "Membangun kepekaan awal atas ruang, huruf, angka, pigmen, tipografi, simbol, dan rantai logika.",
                    "Babak II · Pencerahan (Codex VIII – XIV)" to "Menguji keseimbangan proporsi, ketajaman simetri, dan ketekunan dalam pola berlapis.",
                    "Babak III · Transendensi (Codex XV – XXI)" to "Menyatukan seluruh sembilan primitif visual hingga mencapai ambang Final Enigma."
                )
            } else {
                listOf(
                    "Act I · The Awakening (Codex I – VII)" to "Establishing foundational perception across geometry, letters, numbers, color, typography, symbols, and logic.",
                    "Act II · The Enlightenment (Codex VIII – XIV)" to "Refining proportional balance, symmetry, and calm persistence through layered studies.",
                    "Act III · The Transcendence (Codex XV – XXI)" to "Synthesizing all nine visual primitives toward the threshold of The Final Enigma."
                )
            }

            for ((actTitle, actDesc) in acts) {
                c.drawText(actTitle, 58f, y, h3Paint)
                y += 20f
                y = drawWrappedText(c, actDesc, 58f, y, 479f, 20f, bodyPaint)
                y += 18f
            }

            c.drawLine(58f, y, 537f, y, fineStroke)
            y += 28f
            c.drawText(if (isId) "FILOSOFI EQUAL MINDS" else "THE EQUAL MINDS PRINCIPLE", 58f, y, labelPaint)
            y += 22f
            val equalText = if (isId) {
                "Seluruh dua puluh empat kepribadian Geometria Mentis berdiri setara. Dokumen ini tidak mengandung skor IQ, peringkat, maupun hierarki — melainkan cerminan unik dari cara pikiran Anda mengamati dan menemukan pola."
            } else {
                "All twenty-four Geometria Mentis personalities stand as equals. This monograph contains zero IQ scores, rankings, or hierarchy — it is an artistic mirror of how your mind observes and discovers."
            }
            y = drawWrappedText(c, equalText, 58f, y, 479f, 21f, italicPaint)
            y += 32f

            c.drawRect(58f, y, 537f, y + 104f, goldStroke)
            c.drawText("COLOPHON · VERSA MORPH", 76f, y + 28f, labelPaint)
            c.drawText("Da Vinci Sense · Edition v1.3.0", 76f, y + 52f, h3Paint)
            c.drawText(
                if (isId) "Diterbitkan offline pada $dateLabel · support@versamorph.id" else "Issued offline on $dateLabel · support@versamorph.id",
                76f, y + 74f, italicPaint
            )
            c.drawText("Copyright (c) 2026 Versa Morph. All Rights Reserved.", 76f, y + 92f, labelPaint)

            doc.finishPage(page)
        }

        val out = ByteArrayOutputStream()
        doc.writeTo(out)
        doc.close()
        return out.toByteArray()
    }

    private fun drawConstellationOctagon(
        c: Canvas,
        cx: Float,
        cy: Float,
        maxR: Float,
        radii: List<Float>,
        labels: List<String>,
        goldStroke: Paint,
        fineStroke: Paint,
        labelPaint: Paint
    ) {
        // Concentric guide octagons
        drawRegularPolygon(c, cx, cy, maxR, 8, fineStroke)
        drawRegularPolygon(c, cx, cy, maxR * 0.66f, 8, fineStroke)
        drawRegularPolygon(c, cx, cy, maxR * 0.33f, 8, fineStroke)

        val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(54, 139, 108, 58)
            style = Paint.Style.FILL
        }
        val dotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#8B6C3A")
            style = Paint.Style.FILL
        }
        val centeredLabel = Paint(labelPaint).apply {
            textAlign = Paint.Align.CENTER
            textSize = 9.5f
        }

        val polyPath = Path()
        for (i in 0 until 8) {
            val angle = (2.0 * PI * i / 8.0) - (PI / 2.0)
            val cosA = cos(angle).toFloat()
            val sinA = sin(angle).toFloat()

            // Axis spoke
            c.drawLine(cx, cy, cx + maxR * cosA, cy + maxR * sinA, fineStroke)

            val r = maxR * (radii.getOrNull(i) ?: 0.6f)
            val px = cx + r * cosA
            val py = cy + r * sinA
            if (i == 0) polyPath.moveTo(px, py) else polyPath.lineTo(px, py)

            val lx = cx + (maxR + 22f) * cosA
            val ly = cy + (maxR + 22f) * sinA + 4f
            c.drawText(labels.getOrNull(i)?.uppercase() ?: "", lx, ly, centeredLabel)
        }
        polyPath.close()
        c.drawPath(polyPath, fillPaint)
        c.drawPath(polyPath, goldStroke)

        for (i in 0 until 8) {
            val angle = (2.0 * PI * i / 8.0) - (PI / 2.0)
            val r = maxR * (radii.getOrNull(i) ?: 0.6f)
            c.drawCircle(cx + r * cos(angle).toFloat(), cy + r * sin(angle).toFloat(), 4f, dotPaint)
        }
    }

    private fun drawRegularPolygon(
        c: Canvas,
        cx: Float,
        cy: Float,
        r: Float,
        sides: Int,
        paint: Paint
    ) {
        val path = Path()
        for (i in 0 until sides) {
            val angle = (2.0 * PI * i / sides) - (PI / 2.0)
            val x = cx + r * cos(angle).toFloat()
            val y = cy + r * sin(angle).toFloat()
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }
        path.close()
        c.drawPath(path, paint)
    }

    private fun drawWrappedText(
        canvas: Canvas,
        text: String,
        x: Float,
        startY: Float,
        maxWidth: Float,
        lineHeight: Float,
        paint: Paint
    ): Float {
        var y = startY
        val words = text.split(Regex("\\s+"))
        var line = StringBuilder()
        for (word in words) {
            val test = if (line.isEmpty()) word else "$line $word"
            if (paint.measureText(test) > maxWidth && line.isNotEmpty()) {
                canvas.drawText(line.toString(), x, y, paint)
                y += lineHeight
                line = StringBuilder(word)
            } else {
                line = StringBuilder(test)
            }
        }
        if (line.isNotEmpty()) {
            canvas.drawText(line.toString(), x, y, paint)
            y += lineHeight
        }
        return y
    }

    private fun savePngToMediaStore(bytes: ByteArray, fileName: String): Uri? {
        val resolver = applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, fileName)
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Da Vinci Sense")
                put(MediaStore.Images.Media.IS_PENDING, 1)
            }
        }
        val uri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values) ?: return null
        resolver.openOutputStream(uri)?.use { stream ->
            stream.write(bytes)
            stream.flush()
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            values.clear()
            values.put(MediaStore.Images.Media.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        }
        return uri
    }

    private fun savePdfToDownloads(bytes: ByteArray, fileName: String): Uri? {
        val resolver = applicationContext.contentResolver
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, "application/pdf")
                put(MediaStore.Downloads.RELATIVE_PATH, "${Environment.DIRECTORY_DOWNLOADS}/Da Vinci Sense")
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values) ?: return null
            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
                stream.flush()
            }
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return uri
        }
        return null
    }

    @Suppress("DEPRECATION")
    private fun performHapticVibration(pattern: String, level: Int) {
        try {
            val vibrator: Vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                vm.defaultVibrator
            } else {
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            if (!vibrator.hasVibrator()) return

            val scale = when (level) {
                1 -> 0.45f
                2 -> 0.75f
                else -> 1.0f
            }
            fun amp(base: Int): Int = (base * scale).toInt().coerceIn(1, 255)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val effect = when (pattern) {
                    "detent" -> VibrationEffect.createOneShot(12L, amp(95))
                    "tick" -> VibrationEffect.createOneShot(16L, amp(130))
                    "sealClick" -> VibrationEffect.createOneShot(22L, amp(175))
                    "correct" -> VibrationEffect.createWaveform(
                        longArrayOf(0L, 20L, 45L, 36L),
                        intArrayOf(0, amp(155), 0, amp(235)),
                        -1
                    )
                    "wrong" -> VibrationEffect.createWaveform(
                        longArrayOf(0L, 30L, 55L, 30L),
                        intArrayOf(0, amp(195), 0, amp(180)),
                        -1
                    )
                    "waxStamp" -> VibrationEffect.createWaveform(
                        longArrayOf(0L, 42L, 65L, 20L),
                        intArrayOf(0, amp(235), 0, amp(140)),
                        -1
                    )
                    "grandResonance" -> VibrationEffect.createWaveform(
                        longArrayOf(0L, 20L, 45L, 32L, 55L, 52L),
                        intArrayOf(0, amp(140), 0, amp(195), 0, amp(255)),
                        -1
                    )
                    else -> VibrationEffect.createOneShot(16L, amp(130))
                }
                vibrator.vibrate(effect)
            } else {
                val ms = when (pattern) {
                    "detent" -> 12L
                    "tick" -> 16L
                    "sealClick" -> 22L
                    "wrong" -> 45L
                    "waxStamp", "grandResonance" -> 55L
                    else -> 24L
                }
                vibrator.vibrate(ms)
            }
        } catch (e: Exception) {
            Log.w("Haptics", "Vibration failed: ${e.message}")
        }
    }
}
