// kcmdrive.cpp - loads the REAL System Settings module kcm_lookandfeel.so (no window) and calls what its QML page calls.
//   kcmdrive apply ID    select ID on the Global Theme page and press Apply (layout boxes left unticked = the default)
//   kcmdrive remove ID   "Delete Permanently" in the confirmation dialog: kcm.removeRow(ID, true)  (ui/ConfirmDeletionDialog.qml)
//   kcmdrive pair L D    with "Switch to Dark Mode at Night" on: pick L and D in the two boxes and press Apply (ui/LookAndFeelSelector.qml:72-78)
//   kcmdrive list        the themes the page lists
#include <KPluginFactory>
#include <KPluginMetaData>
#include <QAbstractItemModel>
#include <QApplication>
#include <QMetaProperty>
#include <QTextStream>
#include <QTimer>
int main(int argc, char **argv)
{
    QApplication app(argc, argv);
    QTextStream out(stdout);
    const QStringList a = app.arguments();
    const KPluginMetaData md(QStringLiteral("plasma/kcms/systemsettings/kcm_lookandfeel"));
    auto r = KPluginFactory::instantiatePlugin<QObject>(md, &app);
    if (!r) { out << "load failed: " << r.errorString << "\n"; return 2; }
    QObject *kcm = r.plugin;
    for (int i = 0; i < 20; ++i) app.processEvents();      // the module registers its settings object through a queued call; without this save() saves nothing
    QMetaObject::invokeMethod(kcm, "load", Qt::DirectConnection);
    auto *settings = kcm->property("settings").value<QObject *>();
    auto *model = kcm->property("model").value<QAbstractItemModel *>();
    if (a.value(1) == QLatin1String("list")) {
        for (int i = 0; i < model->rowCount(); ++i) out << model->index(i, 0).data(Qt::UserRole + 1).toString() << "\n";
    } else if (a.value(1) == QLatin1String("apply")) {
        settings->setProperty("lookAndFeelPackage", a.value(2));
        kcm->metaObject()->property(kcm->metaObject()->indexOfProperty("selectedContents")).reset(kcm);   // what opening the dialog does
        bool ok = QMetaObject::invokeMethod(kcm, "apply", Qt::DirectConnection);
        out << "apply invoked=" << ok << " selectedContents=" << kcm->property("selectedContents").toInt() << "\n";
    } else if (a.value(1) == QLatin1String("pair")) {
        settings->setProperty("defaultLightLookAndFeel", a.value(2));
        settings->setProperty("defaultDarkLookAndFeel", a.value(3));
        bool ok = QMetaObject::invokeMethod(kcm, "save", Qt::DirectConnection);
        out << "pair saved=" << ok << "\n";
    } else if (a.value(1) == QLatin1String("remove")) {
        bool ret = false;
        bool ok = QMetaObject::invokeMethod(kcm, "removeRow", Qt::DirectConnection, Q_RETURN_ARG(bool, ret), Q_ARG(QString, a.value(2)), Q_ARG(bool, true));
        out << "removeRow invoked=" << ok << " returned=" << ret << "\n";
    }
    QTimer::singleShot(1500, &app, &QCoreApplication::quit);
    return app.exec();
}
