import ModelEquation
import ModelLines
import ModelGraph

/-! Explicit ordinary equation at the candidate characteristic. The two
    seven-points, the next two prime-order points and the three-point
    use the same coefficients. A route doubles on true and otherwise
    adds its starting point. The last entry is the negative of the start. -/
namespace ThetaWitness.OrdinaryModel.Example
open Lean.Grind

def curve : Curve := ⟨(821621176,648831708),(1209143597,866653227),(2,1)⟩
def invariant : R := (1637649463,917759640)

set_option maxRecDepth 4096

def identification : Identifies curve invariant where
  inverseDelta := (119984271,423063969)
  nonzero := by decide +kernel
  jEq := by decide +kernel
  outside := (0,1368427330)
  different := by decide +kernel
  af := by decide +kernel
  bf := by decide +kernel
  jf := by decide +kernel

def sevenX : Row curve 7 where
  u := ((1576156334,1393464456),(1479337033,1552944400))
  route := [
    ⟨true,(1630442856,1576686386),(933334359,777837907),((923727241,959414522),(317947187,1202017658))⟩,
    ⟨false,(621682269,1584496931),(253636716,777732010),((727351838,1314100730),(168280890,1012510201))⟩,
    ⟨true,(744803235,1491070745),(1002918095,602794287),((1576156334,1393464456),(159272470,85665103))⟩]
  validPt := by decide +kernel
  last := by decide +kernel
  fixedX := by decide +kernel
  fixedY := by decide +kernel

def sevenY : Row curve 7 where
  u := ((475709923,800091125),(181649150,76126901))
  route := [
    ⟨true,(1166366816,1172552591),(876388088,543788207),((930571261,1201260251),(1543764052,134668968))⟩,
    ⟨false,(190441277,709156167),(1552600060,187190008),((201561580,51885851),(615778617,55608547))⟩,
    ⟨true,(1606971622,406514487),(619591321,1370896656),((475709923,800091125),(1456960353,1562482602))⟩]
  validPt := by decide +kernel
  last := by decide +kernel
  fixedX := by decide +kernel
  fixedY := by decide +kernel

def small : Row curve 23539 where
  u := ((1523519624,918362575),(612795246,1447082547))
  route := [
    ⟨true,(648507289,1011200858),(695591571,71734863),((740879145,94088232),(16388095,635207017))⟩,
    ⟨true,(302725967,344544795),(366300956,656312271),((21338896,978518207),(1570283873,1365800097))⟩,
    ⟨false,(96834972,1114950839),(162679547,709794356),((1188687463,1332814994),(1275085410,359125984))⟩,
    ⟨true,(698763976,733687193),(1064882328,53844806),((613306416,983354329),(1447999453,339050224))⟩,
    ⟨false,(1027611620,86083206),(693979719,988609535),((966531545,1092569358),(864809484,305262682))⟩,
    ⟨true,(517724698,233607524),(209747059,488483628),((1188428294,1292698396),(652108529,67384624))⟩,
    ⟨true,(1186288801,861041010),(554788343,1411341931),((1486072862,452778845),(1587674286,193821285))⟩,
    ⟨false,(209689772,1400904538),(255162137,437701654),((1591356021,1044316034),(294445858,527550224))⟩,
    ⟨true,(1320625213,432837355),(781919731,1431566201),((1181685357,1288872971),(802193541,233821973))⟩,
    ⟨false,(1517956498,1556916967),(227561159,182182647),((393741441,1577079612),(65292338,783297979))⟩,
    ⟨true,(1283458007,402964595),(1402970433,866295593),((814565367,349085566),(272783836,497936213))⟩,
    ⟨false,(159233187,226295337),(670128235,1035209791),((339616288,1594170895),(646242622,995027544))⟩,
    ⟨true,(805587420,817768385),(562978698,292931109),((1139144146,770033754),(301274270,4464860))⟩,
    ⟨false,(1392744384,90073251),(876494827,1064665099),((42270203,1021075143),(1621015696,1385284885))⟩,
    ⟨true,(1533050648,930103713),(1588365004,1405098222),((239087072,1097696458),(1456004867,1344983764))⟩,
    ⟨false,(252526713,112530139),(771263383,618557625),((487974629,723023501),(1321709990,403100131))⟩,
    ⟨true,(1486837697,257879287),(265447133,590802645),((457619386,716904362),(275118514,52397741))⟩,
    ⟨false,(1619972347,461127180),(1390349987,509571288),((187282235,106701305),(1395943444,1255459222))⟩,
    ⟨true,(274088041,1468146360),(1364325908,125579203),((1022684105,260699274),(255132845,1474909650))⟩,
    ⟨true,(793555570,974753699),(1094372161,1624263584),((1453537000,1067786299),(662672696,1025117937))⟩,
    ⟨true,(487064744,1465979098),(1423335192,422956765),((1154886199,1051425118),(32786688,1612596269))⟩,
    ⟨false,(538301062,421756538),(1434059552,70598040),((1630699923,41214241),(9097550,357923868))⟩,
    ⟨true,(243988986,1304096040),(827973469,663817256),((1523519624,918362575),(1025814257,191526956))⟩]
  validPt := by decide +kernel
  last := by decide +kernel
  fixedX := by decide +kernel
  fixedY := by decide +kernel

def large : Row curve 51673 where
  u := ((11544326,1582771834),(651999460,370723391))
  route := [
    ⟨true,(759036188,23342488),(387106405,1251049429),((763888035,370197150),(1460999701,1268712891))⟩,
    ⟨false,(1416563750,203489937),(1458397374,105288873),((1480521560,158960607),(1382262152,322369815))⟩,
    ⟨true,(556248617,1071544549),(1303076562,447317963),((1581734554,11267935),(1037153913,973840896))⟩,
    ⟨true,(1203753194,1510807948),(1512642213,1428792787),((1042431750,1607729904),(969218899,501399378))⟩,
    ⟨true,(1596885906,1436185689),(123054946,861203070),((512619199,897152410),(414532600,624921508))⟩,
    ⟨false,(1501868152,717857702),(1262338616,60818308),((60648995,188555867),(700400571,1081619189))⟩,
    ⟨true,(103625955,770554986),(1176420203,77180768),((74690865,1369149091),(1080631035,379377886))⟩,
    ⟨true,(1416686636,170200310),(1620686364,391246108),((1633804405,1209074531),(755492463,838675635))⟩,
    ⟨true,(483934983,990813628),(67976218,500238406),((1337910687,380113469),(493948626,1362444481))⟩,
    ⟨false,(811543385,1327519015),(1389712317,1233041996),((676253521,1298699263),(845911831,626124628))⟩,
    ⟨true,(1278201487,1130598651),(162451213,1114566456),((117974760,547519508),(1281508457,1443376266))⟩,
    ⟨false,(1066692826,1549556987),(429631890,1430552034),((1612096255,242044614),(175292602,1056959260))⟩,
    ⟨true,(346515602,1489751810),(130895247,1099221455),((1361626610,951782379),(1439441685,686431395))⟩,
    ⟨false,(439619497,1240848981),(1154285868,1018987745),((1230929034,1084807070),(1536213886,1510631505))⟩,
    ⟨true,(1118515038,1337112699),(1478229579,261520839),((868353467,315225923),(94288533,1058307513))⟩,
    ⟨true,(1233600652,458721168),(1387660292,412602925),((626197609,742554216),(111763498,1500588929))⟩,
    ⟨false,(1337029519,136652319),(909602442,1024740563),((1566770160,1108857537),(3442529,1105839349))⟩,
    ⟨true,(1247482489,1273593757),(1395551701,1074347583),((177781201,6787100),(157396163,553701188))⟩,
    ⟨false,(1301747447,1187295765),(792384479,366663047),((588197834,559604540),(1475941625,698616516))⟩,
    ⟨true,(387573242,48218007),(279640205,1365296254),((175038820,676812676),(877344597,201093311))⟩,
    ⟨true,(1253200124,135890487),(421405364,729985775),((1295116690,1606932569),(814874256,1356264413))⟩,
    ⟨true,(991015211,694348482),(515237169,196716391),((11544326,1582771834),(986610043,1267886112))⟩]
  validPt := by decide +kernel
  last := by decide +kernel
  fixedX := by decide +kernel
  fixedY := by decide +kernel

def third : Row { curve with D := (1,0) } 3 where
  u := ((1277887161,196886025),(1191092751,1618126125))
  route := [
    ⟨true,(269185537,344402358),(565049895,545018689),((1277887161,196886025),(447516752,20483378))⟩]
  validPt := by decide +kernel
  last := by decide +kernel
  fixedX := by decide +kernel
  fixedY := by decide +kernel

def independent : Independent sevenX sevenY where
  twice := ⟨true,(1630442856,1576686386),(933334359,777837907),((923727241,959414522),(317947187,1202017658))⟩
  triple := ⟨false,(621682269,1584496931),(253636716,777732010),((727351838,1314100730),(168280890,1012510201))⟩
  d := rfl
  s := rfl
  e := by decide +kernel
  f := by decide +kernel
  a := (1057873834,978315246)
  b := (1315273629,1317847934)
  z := (292586007,853068292)
  ax := by decide +kernel
  bx := by decide +kernel
  zx := by decide +kernel

def certificate : Certificate curve := ⟨sevenX,sevenY,independent,small,large,third⟩

variable {k E : Type} [Field k] [IntModule E] {pi : E → E} (h : FieldData k)

theorem geometry :
    Smooth (h.read curve.A) (h.read curve.B) ∧
    (h.read curve.A)^size = h.read curve.A ∧ (h.read curve.B)^size = h.read curve.B ∧
    h.read invariant * h.read (discr curve) = 6912*(h.read curve.A*h.read curve.A*h.read curve.A) ∧
    (h.read invariant)^size = h.read invariant ∧
    (h.read invariant)^(1638609503:Nat) ≠ h.read invariant := equation h identification

theorem signed {w : k} (square : w*w = h.read curve.D) : Signed curve h w := by
  refine ⟨square,?_,by decide +kernel⟩
  intro bad
  have nz : h.read curve.D ≠ 0 := h.nonzero (w:=(327721901,655443801)) (by decide)
  rw [bad,Semiring.zero_mul] at square
  exact nz square.symm

variable (g : LineSections pi (h.read curve.A) (h.read curve.B))
    (d : Degrees pi) {w : k} (square : w*w = h.read curve.D)
include g d square

theorem trace : ∀ x, pi x + d.dual x = (3-2*p) • x :=
  certificate.ordinary g.model d (signed h square)

theorem tested (cap : ∃ f : {x : E // (7:Int) • x = 0} → Fin 49, Function.Injective f) :
    ∃ r : SevenFactor (exchange pi), r.P = Axes.proj ∧ r.RationalSeven ∧
      (∀ z, r.V (exchange pi z) = p • z) ∧ ∃ z : Axes E, ThetaCover.Diagram.Three z ∧ z ≠ 0 :=
  certificate.direct g.model d (signed h square) cap

theorem both (cap : ∃ f : {x : E // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    (thirds : ∀ x : E, ∃ y, y+y+y = x) :
    ∃ a : Conjugates (exchange pi), a.P = Axes.proj ∧ a.t = 3 ∧ a.s = -6320350935 ∧
      ∃ u v : Jordan.Seed (exchange pi), u.P = Axes.proj ∧ v.P = Axes.proj ∧ u.x = v.x ∧
        ∀ e w, u.read e w = v.read (-e) (w.2,w.1) :=
  certificate.both g.model d (signed h square) cap thirds

/-- All these assertions concern one and the same surface and operator.
    The product model supplies the duality of the exchange and projection
    and the frame on this source for division by seven. -/
theorem product (cap : ∃ f : {x : E // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    {A : ThetaSections.Space k (Axes E)} (S : ThetaSections.Square A)
    (L : ThetaIntersection.Adjoints (OrdinarySites (Axes E)))
    (m : SevenFactor.ProductModel A L)
    {v : Axes E → Axes E}
    (frob : L.rel () () (exchange pi) v) (norm : ∀ z, v (exchange pi z) = p • z)
    (projection : L.rel () () Axes.proj Axes.proj) :
    ∃ r : SevenFactor (exchange pi), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = v ∧ L.rel () () (r.U yes) (r.W yes) ∧
      L.rel () () (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes E) ∧
      ThetaSections.Regular A (SevenFactor.Image.space r S)
        (SevenFactor.Image.sectionMap r yes) := by
  obtain ⟨r,hp,yes,vf,_⟩ := tested h g d square cap
  have hv : r.V = v := by
    funext z
    obtain ⟨x,rfl⟩ := r.onto z
    exact (vf x).trans (norm x).symm
  have f : L.rel () () (exchange pi) r.V := by rw [hv]; exact frob
  have proj : L.rel () () r.P r.P := by rw [hp]; exact projection
  have component := r.component yes L m f proj
  exact ⟨r,yes,hp,hv,component,
    (r.pair yes).conjugate (i:=()) (M:=OrdinarySites (Axes E)) L f proj component,
    SevenFactor.Image.injFirst r yes,
    SevenFactor.Image.sectionRegular r yes S (m.regular f) m.cover⟩

#print axioms product
#print axioms identification
#print axioms independent
#print axioms certificate
#print axioms geometry
#print axioms signed
#print axioms trace
#print axioms tested
#print axioms both
end ThetaWitness.OrdinaryModel.Example
