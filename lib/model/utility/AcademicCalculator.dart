import 'package:unitrack/model/objects/exam.dart';
import 'package:unitrack/model/utility/cfu_media_proiezione.dart';
import 'package:unitrack/model/objects/Simulazione.dart';


class AcademicCalculatorSim {

  static SimulazioneEsito simulazione(Exam esameSimulato,List<Exam> ori,double mediaPrima,double proiezioneprima ) {
    

    final List<Exam> lstTemp = [...ori, esameSimulato];

    final int cfuDopo = AcademicCalculator.calcolaCfuTotali(lstTemp);
    final double mediaDopo= AcademicCalculator.calcolaMediaPonderata(lstTemp);
    final double proiezioneDopo = AcademicCalculator.calcolaProiezione(lstTemp);

    return SimulazioneEsito(cfuTotali: cfuDopo, mediaPonderata: mediaDopo, deltaMedia: mediaDopo-mediaPrima, proiezioneLaurea: proiezioneDopo, deltaProiezione: proiezioneDopo-proiezioneprima);


  }
}